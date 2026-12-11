%% random forest regression 
clear;
clc;
import define_AQI_value.*
load("variable_forest_model.mat");

PM25_lag_1h = [NaN; PM25(1:end-1)];
PM25_lag_3h = [NaN(3,1); PM25(1:end-3)];
PM25_lag_6h = [NaN(6,1); PM25(1:end-6)];
PM25_lag_10h = [NaN(10,1); PM25(1:end-10)];

PM10_lag_1h = [NaN; PM10(1:end-1)];
PM10_lag_3h = [NaN(3,1); PM10(1:end-3)];
PM10_lag_6h = [NaN(6,1); PM10(1:end-6)];

PM10_change_3h = PM10 - PM10_lag_3h;
PM25_changes_3h = PM25 - PM25_lag_3h;
PM25_changes_1h = PM25 - PM25_lag_1h;

PM25_std_6h = movstd(PM25, [5 0], "omitnan");
PM25_mean_6h = movmean(PM25, [5 0], "omitnan");

Table = table(dates, PM25, PM25_lag_1h, PM25_lag_3h, PM25_std_6h,...
    PM25_lag_6h, PM25_lag_10h, PM25_mean_6h, PM25_changes_1h, PM25_changes_3h, ...
    PM10, PM10_lag_1h, PM10_lag_3h, PM10_lag_6h, PM10_change_3h,...
    Temperature, Wind_speed, Rain, Pressure);
%%
%[text] ## Training our model
train_end_date = datetime(2016,7,1,22,0,0);

% the target is the PM2.5 concentration in 5h
target = [PM25(6:end); NaN(5,1)]; 
target_dates = [dates(6:end); NaT(5,1)];

valid_rows = all(isfinite(Table{:,2:end}),2) & isfinite(target);


train_idx = target_dates < train_end_date & valid_rows;
test_idx = target_dates >= train_end_date & valid_rows;

date_test = target_dates(test_idx);

X_train = Table(train_idx,2:end); %removing date from the training
X_test = Table(test_idx,2:end);

PM25_train = target(train_idx);
PM25_test = target(test_idx);

% training our regression model : using a bag method, with 200 learning
% cycle 
peak_threshold = prctile(PM25_train, 90); 
weights = ones(size(PM25_train)); 
weights(PM25_train >= peak_threshold) = 3; % giving more wheight to picks  

PM25_increase = PM25_train - PM25(train_idx);
increase_threshold = 20;
weights(PM25_increase >= increase_threshold) = 5;
Random_forest_model = fitrensemble(X_train, PM25_train,...
  "Weights",weights,...
  "Method", "bag", ...
  "NumLearningCycles", 200, ...
  "Learners",templateTree("MinLeafSize", 10)); 

forecasted_PM25_5h = predict(Random_forest_model,X_test);

%%
%[text] ## computing AQI value & creating files 
define_AQI_value(forecasted_PM25_5h, PM25_test, date_test,"Random_forest") %[output:97509a3a] %[output:5e023b7f] %[output:1fad4955] %[output:894865a0] %[output:98971096] %[output:32fda55d] %[output:9e60eb11] %[output:3dc68dc8] %[output:07e0eade] %[output:9cba1f09] %[output:46f8a1b5] %[output:0360f532] %[output:9e9f34a9] %[output:47623e84] %[output:4f0be59c] %[output:64525dec] %[output:43cbe792] %[output:7c9f3c8f] %[output:382be866]

% create file with forecasted value 
edit results/forecasted_PM25_forest_5h.csv
Forecast_table = table(date_test, PM25_test, forecasted_PM25_5h, ...
    VariableNames = ["dates", "observed_PM25", "forecasted_PM25_5h"]);
writetable(Forecast_table, "results/forecasted_PM25_forest_5h.csv");
%%
%[text] ## Plot
figure; %[output:5964a1e1]
plot(date_test, PM25_test, "b-", "LineWidth", 1); %[output:5964a1e1]
hold on; %[output:5964a1e1]
plot(date_test, forecasted_PM25_5h, "r--", "LineWidth", 1); %[output:5964a1e1]
legend("Observed PM2.5", "Forecasted PM2.5") %[output:5964a1e1]
xlabel("Date"); %[output:5964a1e1]
ylabel("PM2.5 concentration (µg/m³)"); %[output:5964a1e1]
grid on; %[output:5964a1e1]

saveas(gcf, "visualisation/PM2.5_Random_Forest_model.pdf"); %[output:5964a1e1]
%%
%[text] ## test
% first, we test the lag in the predicted values
max_lag = 15;

lags = -max_lag:max_lag;
correlations = NaN(size(lags));

for i = 1:length(lags)

    k = lags(i);

    if k > 0
        a = PM25_test(1:end-k);
        b = forecasted_PM25_5h(1+k:end);

    elseif k < 0
        a = PM25_test(1-k:end);
        b = forecasted_PM25_5h(1:end+k);

    else
        a = PM25_test;
        b = forecasted_PM25_5h;
    end

    correlations(i) = corr(a(:),b(:),"Rows","complete");
end

[best_corr,idx] = max(correlations);

fprintf("Best lag: %d hours\n",lags(idx)); %[output:5382c9b9]
fprintf("maximal correlation  : %.3f\n",best_corr); %[output:101f63a2]

figure; %[output:2e9c692f]
plot(lags,correlations,"go-"); %[output:2e9c692f]
xlabel("lag (hours"); %[output:2e9c692f]
ylabel("Corrélation"); %[output:2e9c692f]
title("Temporal lag"); %[output:2e9c692f]
grid on; %[output:2e9c692f]
saveas(gcf, "visualisation/correlation_forest_model.pdf"); %[output:2e9c692f]

% then we compute the weight of each components of the model 

importance = predictorImportance(Random_forest_model);

importance_ratio = importance / sum(importance);
figure; %[output:287c08e6]
bar(importance_ratio); %[output:287c08e6]
xlabel("Predictor"); %[output:287c08e6]
ylabel("Importance"); %[output:287c08e6]
title("Random Forest Predictor Importance"); %[output:287c08e6]
xticks(1:numel(importance)); %[output:287c08e6]
xticklabels(X_train.Properties.VariableNames); %[output:287c08e6]
xtickangle(45); %[output:287c08e6]
grid on; %[output:287c08e6]
saveas(gcf,"visualisation/Random_forest_predictor_importance.pdf"); %[output:287c08e6]


%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":20}
%---
%[output:97509a3a]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":6,"type":"double","value":[["26.0000"],["21.4557"],["46.4401"],["40.0128"],["43.2530"],["35.9383"]]}}
%---
%[output:5e023b7f]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":7,"type":"double","value":[["26.0000"],["23.0000"],["46.4401"],["40.0128"],["43.2530"],["35.9383"],["35.6650"]]}}
%---
%[output:1fad4955]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":8,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["40.0128"],["43.2530"],["35.9383"],["35.6650"],["42.3295"]]}}
%---
%[output:894865a0]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":9,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["43.2530"],["35.9383"],["35.6650"],["42.3295"],["49.8891"]]}}
%---
%[output:98971096]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":10,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["35.9383"],["35.6650"],["42.3295"],["49.8891"],["47.4646"]]}}
%---
%[output:32fda55d]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":11,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["35.6650"],["42.3295"],["49.8891"],["47.4646"],["76.6422"]]}}
%---
%[output:9e60eb11]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":12,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["42.3295"],["49.8891"],["47.4646"],["76.6422"],["95.0108"]]}}
%---
%[output:3dc68dc8]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":13,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["49.8891"],["47.4646"],["76.6422"],["95.0108"],["107.2549"]]}}
%---
%[output:07e0eade]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":14,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["47.4646"],["76.6422"],["95.0108"],["107.2549"],["113.0384"]]}}
%---
%[output:9cba1f09]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":15,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["76.6422"],["95.0108"],["107.2549"],["113.0384"],["110.9091"]]}}
%---
%[output:46f8a1b5]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":16,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["95.0108"],["107.2549"],["113.0384"],["110.9091"]]}}
%---
%[output:0360f532]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":17,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["107.2549"],["113.0384"],["110.9091"]]}}
%---
%[output:9e9f34a9]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":18,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["68.0000"],["113.0384"],["110.9091"]]}}
%---
%[output:47623e84]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":19,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["68.0000"],["55.0000"],["110.9091"]]}}
%---
%[output:4f0be59c]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":20,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["68.0000"],["55.0000"],["46.0000"]]}}
%---
%[output:64525dec]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":21,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["68.0000"],["55.0000"],["46.0000"]]}}
%---
%[output:43cbe792]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":22,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["68.0000"],["55.0000"],["46.0000"]]}}
%---
%[output:7c9f3c8f]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":23,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["68.0000"],["55.0000"],["46.0000"]]}}
%---
%[output:382be866]
%   data: {"dataType":"matrix","outputData":{"columns":1,"name":"total","rows":24,"type":"double","value":[["26.0000"],["23.0000"],["22.0000"],["31.0000"],["33.0000"],["55.0000"],["67.0000"],["91.0000"],["106.0000"],["113.0000"],["111.0000"],["94.0000"],["68.0000"],["55.0000"],["46.0000"]]}}
%---
%[output:5964a1e1]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAHEAAABECAYAAAC2ydrOAAAOxUlEQVR4Aezde6iVVRYA8M2J6YE9pdekqYEUYX8MWcZNqitDU1YEZiRGYTFGUlY3COsPSSlhJgmyKaMyQhESowdKNX8EqTFRWsYQSdA4ZFqR1ljdit4657e96\/Cd47nel\/d4rp2L6+zvW3vtvddea6+1117fd46l4cOH7wbjx4\/fvWbNmt1LlizZPWvWrN0bN27MpXvXkydPznRoW7BHZs0ih1Lq+vvoo4\/SwoUL09ixY9PHH3+c3n333XTnnXemCy+8MK1evTqtX7++i7JVNJsEKkrEGEVNnTo1K+zuu+9ObW1tGR555BHVLWhSCVSUeN5556Xnn38+KZuU1xZb3UigokRW+N1336WrrrqqG9IWulklUFEiCzzllFPyHvjmm2+mIrz66qstC21WDZb5qiiRJV588cV5D4y9MEp49WX61r8mlEBFiSyx3p7YHb4J5\/K7ZalESdzlokWLEneqLLpS96SzY8cORQuaUAIlbpK77OjoSJ999lnq6OjYy6U6djhHNiH\/LZbKEqi4U8pcu3ZtYnlFS3TNUllsmb71rwklUFEiJV155ZXpmWee2csSWSolNyH\/LZbKEqgosXydOjs704YNG1y2YAhJoKJElrZ58+Z0yy23DCH2W6ySQEWJ3OnZZ5+dTj\/99KqDfmtPJKbmhooSWaK9Lw74xRJefXNP5ffLXUWJv18RDP2ZVynxtNNOy08yuFDZm0suuSS9\/PLL6Zprrhn6Mz2IZ1BRIgU++OCDyZOMhx56KP3888\/pww8\/TO+\/\/36aNm1aUn8Qy2FIT62ixBNPPDFP5LHHHstlfLzwwgv5MurzTeujqSRQUaLAhRXOmTMnHXXUUZlJkeqCBQuydarPyEH6WLx48V5RMbd+sMGcOZvSww\/\/e59zJYu+iLmiRI1mzJiRpN5mzpyZxowZk+bPn5\/ftYFXP5jgeFOMiAfj+q677torG9XocebO\/W+aOfNf++SDLPoi6yolauh9muLEvGsDXwu33XZb1Wp64IEHMonzplwrCxIcxV5apA\/a3KD1MWAJVClRFEoBSj0TtnuKcV+EkSNH5sAnFB7KlvHxpty1116bya+44or8VsCll16aBEzgrLPOyrhM0PoYsAQqSmQx08pRqNcTn3322dwxxVCIfVJ9RnZ9nHzyyenzzz\/vuttTULZnkp988kny6Eoa75xzzkkTJkxIhx56aH4V8u23304\/\/vhjxu1pdfB9btv254ZOqsTtAU8vKIAFuQ\/w3im8+sApBT3qXAcsKj9YPvLII1P0oR6de3j1+tEfXLRTmrVyMMERajD7j75XrpxctdUEXrlp0wnpvffGV+oXlwM6cx8IlMIdtso979g2Wg6CmIkTJ6Yi9FWhFXfa14Yt+v0ngTfeeCMVoa89t5TYV4k1If2AlCiQEb3y9SCOFIKgZcuWHdAI9PHHH6\/K+eIJf\/gMwLs5xPFHGToSoa9bty7BoUGrHZy6oFMW69GYO3yjoN9KxLhsjmg29hHRqOBhxIgRjeK\/T+PISHV0dFQO2iLveOP9q6++SiLp6HD8+PHp+++\/z7eOTTFPgciUKVOqcsmjR49OX375ZQ7oyKIRyZHMWNdHv5Xo2EAIkgNdfSVHEoKaNGlSRjmaWJlWMaVb1e5BPVysYHSvvPJKjuCefvrpFHjWtGLFijRr1qzK05aiZTjXRt\/HHHNM5qG3H1u3bs2kxgCOUIGjlJinb4x5OJCJuz5OOumknOESeRf56arusRi1a1ePNPsiKO3c+b\/UG+jsXF3Vj8O+82AVsnwTZ0dHCik8K5Oyrfhx48blAz+cB81l8tTe3p7COrSlCPgvvvgiW8wTTzyR9GURSBwQICGzev1YKM63UmqjRo3K1jB37tx09NFH66YK9OOYQ9HA1\/i4XUTffPNN+uGHH9K5556bwTWcugA83HvvvfnxnHNw4Mni9ddfz\/zWs9Sg666cUx53dWdnd9U94kvDhs1OvYHDDltR1RkFYr4KWb6xgstFTprHS1cbN25MLOO1115Lt956a7YwlnjBBRek448\/PoVgnSujPYXqR+Kdwlg+d\/fOO+8kNGgpQlt9yPVSMOFqs23bNs2rgJfoKLjT2vdpN23alLhRiw2vxcb2QQq87777UiRDop4HAu5ZqsRGX576jPrtt3TqAKyxRDm9BUwGUJAzDtcXOFZkta9ZsyZnaOwV6gjGqjb5iy66KK9Y1nnGGWfkvaQoWK5LmyJYBOeff362SONScKx81qhP94THSoFFU+yjN9fbt2\/PX7LlHmWWoo05svbZs2fn724GPsply5blAMi9xWaxWEjuewMjfh2Zdu0alfrrVvu9J2KS2\/KuKosA3BO39umnn2beb7rppmx18NyWyaIDFsBTTz2VuFzWBAcshNy48EH5rIxFGldf+kQPWDULsIfZl5YuXZotv9BFry5DcRYci9bo2GOPzS5flknfxhPl3nzzzcn+bMF4BhtyULrXtrcwJm1JgFtN\/fjrtxKNRaD2NtbQ1taWwj0RwPTp01PUBZ6VBa067QUMgVNyS3BKYwRoGzj96xM9iL7Uu2eZl112WZXb00Yfxow+o4zx0OhXP+qU999\/f56XfgPQ2KvNURt94kG90r32fYXpP\/2UQF\/bDUiJfR2sRd+zBNp++mO6\/vqRPRMWKFpKLAijGS4n\/vprWr9hWJ9YaSmxT+IaHOK1qT35szPaG133JcjptxKF3OvKaSkbfYDABQONBue3e+65p1fD4ltgVCQWfcYcohRgoTVH10FvLIEUnKBGkBNt9BN0ytp6tHDqikB5YGmakeaneek\/IyYm96mXf\/1Wov4\/+OCDfFxo6\/qpFIEDfKNBWH\/ccccNaFhHlJiHI4\/oV\/JA6k0ZwjfWL7\/8kseSORIxa6dNe3t7Vb44zorq0AiIBEK5ceFj+9\/\/lv4xZVUau\/yv6Z8T5qS\/\/GFBKpX2ZJAKZN1eDkiJ9XqNlWp1WsVWM5xV6J61WrHqgXv9oLHC4ZTurXb3IHD60w+c0pFGWO\/wr99iG9e1fct7wvUWZI4cb0IhEgEUp73oFbj2TWrnQ9cBzskSEXGEwl\/UFcuFC8elZesmpTvu+FPavPnU1Nk5tVjd43WVEqV+uoN6Z5gzzzwznwMJNIQsWewgb+VFCkqGBSdSZM5QVmysTgd3wi620\/66666reofHt5hZgcTBc889lz2Ao4SEu+Q0S3JYZzXeGjC+cQlO32jgnCWPOOII7FSBRWAegNDXrl2b0Eq\/4dHYFpa2eCk2ZqX4kE0qHi8kDbZs2ZJ5NV\/z1kex7f64rlLi1kMOSd1BvcGK7jTORyYtw4LeAVwWxYHZKt2xY0eqXZ2ER9jFdlY34X\/77beJtRGs1zz06WVmlgenjmXCA0IbM2ZM\/qKsem0AHigYDd6M5boIFgElBzg7Rr02LJAiKYqLjTpKefTRR9PKlStTsY1697HFmDuLNn91+xOqlDh72LDUHSyss3rrMWKlshZ1o0ePzl8H+Prrr91moFiPbazMEJiJakcJiCiQtV1++eXphhtuyCvZVwrUWekWjLZBAw8oysoPS0SjL8KLvpXGQt9bwPMJJ5yQH1VJ+0U7C6i7fCoaHga4llhXRlbIdQBLtt3gFU4bi7AIse2or4UqJdZW9ueeu5RSw4Bk94svvlj1VhwlcFVcFhqAae3CwpTLly\/PudJIdeFFwh2tNuDqq6\/OTxTUsWiLhwuMNmgIprbvepaoj+4AzzyJetdKYJENHz48xVxiSyFw44qCBUj4CFnUC2yefPLJ\/Msl+gQ8kQUIOsoJe+7bHNTVg34rUT5TdFbbqUmGpdiz0MGxtpgAN4PBAEyjiXbKVatWVaW7tEcHol30H\/2pA1GvVFfbdy3faLSrnQveg9b4AE3QuzdGAL6NBY\/GfEWk6oNX7WthyZIl+alPLd69\/VwgpV\/39aDfSqzXWQvXPwlw1\/Vactf2cxZdrz5wLSWGJJqwjO2BRe+LvZYS9yWdA1gn2HFcEhn3xEblDXCbbwuqf12yEfJwJq6npH1Fs7X0pYh+lDZgZURiiEVGxZAdTUCRtkjnzKWt0F7I73ggYizS6MOXa9CgDTC2foFreO3RFwEOBK5Ir537qOuuNC88GaPYBq9wwJFg586dyb6ERp3+zLE4Ppw6bYqgf+PgR3t1xXaiVrhacBQim55cqXZV7tTB1WuIVgemDI5o\/vz5ir1AxCQiQysKiwFFenAiMg9OI1or0uhM9IcGbYD+9Atcw2uPvghwIHBFeu3cR113JX7xZIxiG5ElHLj99tuTo4RjAxp1+jPH4vhw6rQpgv6Ngx\/t1dW2izrt9QNc19LB14MqJcomOIhbdYgN7sfdvTdDwXADhlYH+10CWYle73Ng9U6MEcIfu5ZqUkobKVvQfBKo\/FQmM+e\/x5Rzj9wHVmUdZE9YI6uEG2pQzPBEoCLFJfrraS7acqM90R3o+myJwQQfTJlKOH6ZH+ez3Q9VsDjt7+YGBBieOvRGkUNhzlVKHAoM7w8e5SFtId4o1x+PE1aqdA\/kYz0FCWuEUw96a836H2zoUYkCGgwrB5uZRvXPs7BOCXWpLVuG4w4rdXRoLz+hf+mll5JrxwGeqUjHqvHaXdSurpHQoxJNWJisbCRjjRrLMceWoTSmrycoa0EKzO\/BOjeKDzyJEbU3g0vOSrTKPGDlJpTuYxIs8GCzRIKngJgjd2nuIKws6opl8S1wdFxyvLZRpGv0dcmEfM\/grbfeyg9fPWj1H32JzBrNTKPGI3gKYHX2OcqRUeFO62Vdgi+uFU0AC24GD1UyIUx67UEpIjUhD3YbpUjjNhI8o+Ma7XvFcS1o+2ERF9cS0ZQdXor18lDaBM2BKktxiI9DPUasLl+Wocgbb7wRakgD4bMw7hJwpd6Ss7dRJIVKdixdujT\/quThhx+eLG6WGtGpPdPLVryUPvTZLOfnkolgRoRWtDyK5C68j8L1DFUtynGG+4tSoGbe5qR0r04ed968eTlXav68ErzoFG3cw5ENGvgDDTmwwQymTLiWIRNQh6a2rnXfHBLISmwOVlpc9FcC\/wcAAP\/\/\/XLY\/wAAAAZJREFUAwAx7vOTCx55gAAAAABJRU5ErkJggg==","height":84,"width":140}}
%---
%[output:5382c9b9]
%   data: {"dataType":"text","outputData":{"text":"Best lag: 5 hours\n","truncated":false}}
%---
%[output:101f63a2]
%   data: {"dataType":"text","outputData":{"text":"maximal correlation  : 0.970\n","truncated":false}}
%---
%[output:2e9c692f]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAHEAAABECAYAAAC2ydrOAAAQAElEQVR4Aezdb6iWVbYA8M3xX5aeQqN\/lhWVEdNtGLOsjBQiiwrFirwKQ18qwgzqQwURJRFCEjchi6gPQ1\/0FppcpyCIO1Rc+2PmQFMMSGBZY9ktGc6cycwZ731\/W9fDPo\/v6bznnPccz3EU17v3Xnvttddea6+1936e\/b6nY8qUKf93DEa3DjrSsX+jXgPHjDjqTZhSDyPed9996f333z8M3nrrrTR79uyjYLhH5xAqIzLSggUL0tq1a9OVV17ZA6677rr04YcfHp0aOApGVRnRWLq6utKWLVtkj8Eo0kBlRJ72+eefp2XLlo0i8dsj6lNPPZXeeeeddPvtt7eH4TBzqYwonM6cOTPNmDGjLWviyy+\/nNq5lpIPP3wHo6NY96X4nHvuuen8889P69evT6+++irUgAFPewrpgJn0o+ELL7yQJ15lRJ5o7auvh8rw6vvBf9SQ7tixI916663p2WefHTUyE1T0uOiii2RTh5nzzqFQYlZu2LAhbd68ufLGd999N1199dUp6t54440Eoo1ZhwcIXOZ86OOhhx7KvMq64KUNINAh8h6J8KYdGnzKSh7JM3lo8NuwYUOWs6STxx8PMGvWLKgKSvmDX1TqQxtQ8i7lUod\/tClTePXAOLRTT2Z9wdMlCP4xFnUAD21KIPM111yTxo8fnx544IHUcf\/996eff\/453XLLLenpp59Oxx13XOro6Mi7VHVjxoxJK1euTNOmTct8Jk2alAxu7ty5uXzbbbdl2qVLl6bvv\/8+LV68uFIk2rfffjvho4+bbropt1mxYkXq7OzMeLthAhEsVx76MBi8tNMeH\/wOVbecUNwVV1yRtm\/fnnfcZUN15DdRyW9jZ7Lom\/LOOOOMLOMzzzyTTj755HTPPffksZFL+BWl8MUfrzrviy++OLcnv3Foh7d9BwPgS5fluFrRjahBZjzx6Pjuu+8S4TEaO3Zs2rt3b+ru7s67VCH0m2++ybJdeOGFOWWojz76KOcvvfTSPAHsaCMsCU3yCHSye\/fuVPaxcOHCRDm7du3KxxZt9XfmmWdqUsFll12WFbdt27YedBVBixkyIjXbpVu3bpVkiLqPP\/44kdnGzuS65JJL8joZMlorTdqHH3440xmjcfEue4jMrPahjUnLOVavXp3oFwnexh96pEv5si767U03aEuo1sR9+\/al\/fv3p9NPPz13qGPuzAN5Y3RUNj7ttNPK4mF5Rvzyyy974LUxCw0ef\/0YIHwPwmEo6JMsQhJZRATlCy64IEeKZiJEKLz33nvTc889l3hEMzqRBU+bJp7IMCWdiWvilLiQp7+6qYyI2YMPPph+\/PFH2QoIOWfOnPTJJ59UuMh8++23OS6fffbZgeoz1YZxhSHhKOCOO+5o2tbAmlb0A8kwp5566mEtQhYhKeTgcdaniE7CX9nw8ssvz5NcOOVtZV2Zt\/Yy1KpVq3IkKuvkTdw675CnVd3gA3oYEWLTpk2SvM6ZQY4d4nZG1j6EIagIS+gs2GYrfDMwGcxKIQVdzFhpSR9hJuhCeUFjwIxjAkXojboyJaNJQ6nwkcqrk5KfQhkPwAmt1kG8yWlcxieM4if8w9MP+jqU8t188815CUET4w\/ezepizHTCm6Xa9gaHGTEWzaWNjYpQZ0ZabJsxMBPNSGFIZ+ecc0566aWX8hrWjD5w+OGLv354u36jXirUmMXy6ObNm5fXamXw2muv5fVYKOTFZj18HULGCFFlfdSR3wbLeqhPfVv\/vvjii7z7W716dd43kFubLxp4beAtQSZT3dNL+WyeyIf\/Kaeckp5\/\/vlK9htuuCHt2bOnEksffekGcUxA4+\/AFPKVV15JL774Yj4OEBAOmBXw6CzowCDVAcovQ5FBwlNs\/Xxph6ktwCfaUZg2dbCxwgMdenl80ZV1NhAADd7qSyhl1B4\/ODRSZYA\/vvAgaNWVvEv8jTfemHe9+AC0UnzwUxai5QG83Sn+It0TTzyRlyRGJjvQl3agN93QM75oOjDVCFInkHWAR6fj\/oKQYxKYDP1teyTpD0w\/kPY+tDd1bepKe37Yk\/76x79WKfxgZLNT5r08GeDFO6UDgSqcUrb1QFoyUt7QOERLS3wreeuMWSfEmmmttBkJNAzYvaY77VuyLx0460Aau3lsmrhqYurY2ZHU7X14bzbqQI3JYcKLOMxgnCQ1\/nUwjkXbjOAtUutbgHKDrukOC\/6XQGgQeurHjF9qMxLq9s\/Zn\/4x5x+p46uDRmNIBlPOBn2qYdBGHWPy1CMtcw6nZoL4bNcoNTtKEG4ZZCiEddaKCXOk0\/Vb16el25emk545KQ+VIRd1LUrLTliWPXDmb2am303\/XWK8Uy8\/eGRBM3fH3LyXaJf8dJIFaPGjCqfWPMaStti2LWS26OWEOVL5ZauWpfm75qc1U9ekv4z7S5oydUoe3+\/\/9PuMU9hy\/Jb027N+K5t2b9mdUx8bOzemX\/3vr\/IGpx3y0wm+rUJlRA08L2w2m4RbYRfN0QjWua+u\/SqH0BhfDp\/WwMaaCDexEUKBPBBipYHjkTY\/2sEPJ1RGZCQPbD298MTAucmsko\/nl8Mp2HD0xXiU3vVfXWn7ku1VlwwjZKqHtKGxydl\/9X7FvNGJOnj1kxdMziFXu+FeJysjku6nn35KNiGeNsSTDVtfz\/8YGc1AQIi27jo\/DaT9ULRhBDtQSh+3eVzu4qTfnJQYhGEyovGBLoC3NVA9\/tvsgLJO\/u9r\/t6DbigLlRG9adCRp+6eBtiper2i7EmDuqMJqh1oI2SG0fb9+77EIIzGGyesm5AYtT7ucf8zLnujOgYTWoNH0CoPl0dWRrT79MiJ1\/FGIdQjHU9vPE\/lTSHgaE4ZSAgFxqHMYDPWzci7TkZxjOCh49eNR5IYM2cOfahDB68tHoBRkcBJ0QzHOlkZUacMFTtUj3usiaBZGEQ\/moCSGc76xwjKlE3xvKZcE8fsHJM98G+b\/pbXOV6L1o6VgYF2E\/5zQrJORhlPOsFP\/XCtk9Vhv9muNHCjeXdKsXXjUXAoWz04\/rvjE0PxLkaAQ6NsrfTERrlzQackG5eX8TYgDOeKxoc8gG8U83\/5oVonq8M+j+sNbEp4aZZmFH0wRGxe5InOayJP0XABPDSMBcfYJyw\/QbYHMCSDl8j6OsloJkPQ4KXM8CZV4NuRdrSDyUjjwUgUJXRSJvl4lLQEdZQLN\/VPUyX5mSgcI\/HAjGzywdjCa\/A1AfBTZng8yBFNY8LAoW3npqeHET2w9hBcGJVef\/31+WabXWoIM5LTrCBvHhrnPopSplQy\/3P6PyU5ZOZM44OiHS+kDvvSBjrBMZJ8X8BgvBtob53kcWG0aG8Hq946KYVvlyE74gIqA7rt1t3dnRz4vb120P\/000973GDT+UgDxgrPC+OFokrjwdmshGG1ix3oWf99Vl7n0DBMf8YovKLHT7jkkTZHDAsP1JkcY74ao5gnEzpyZ8QgPjo8avNC1TUEfBzupQHeUMt7KSwdaUA53Y3XRmE88lEevPyk5ZOqnWZ4RxiWwRgV7Q\/\/9kNW7C+FUPx6A4YUgqOeNzISWYC+4JxF0YQx4ZQHAx3Oh14XecfV3fBC9y4nT56cebrS8OSTT+ZrESNlY0PhZq9QFC9rKYvA4WHygOKsi9ooB\/ASeXg0lH\/tndfmd4bwAwUhuFwn8SGbTY\/JARiNR6prF\/RYExnTFYo777wzuS\/jvodDP3y7OhwoHwrPxju03lFO8GII+fAwSlPWBvAE5TAeRWrDeBRL+erbBcJx9ImndZIc4YXqjaWkQTdQ6GFETBzsy6OGQz98C9B2EgM3WF5nrYmQyQABOmUIZXmAjoHkA9QznrK8Nu02Ht4BZXglO1DXubAzGZMHCCZVO7yyMqIH3HakUp21Amg9CIjdrM1RvZ1rfuqBG9Ot7HQr49W8jvKBev1IlRlZnnea5eo8SZGqh1cvz7gMqG6owSQRXsPjTK4I70I\/Q4a8g5GlMqI1z5rogXerDJctW5aE26VLl+Ym7lDmzKEPRp00aVK+w8q7586d2+fXxyi7+9BGxSyNQTKAujCAOt3AMZKtu3J4m1murF7bMB7Fwg8nhFeSgzyMp\/8Yi\/xgoDIir\/LmwgNvXlMCb1NfdqSM\/uuvv87fT3DZNl5fBZ0drS\/ouHAbuL5SA2QAs9f2P4xiwJTA6\/BAZzbLA7Ncqq1UO\/RH0njkCDB5jIFnSpWjbrBpZUSe6PEaj6kDvPp6Z86SpYF4He8LOre2p0yZki\/gmhRCa9T1llI+4\/Eu3iZlDGuKWazMePKlIuIwrT3e2vRHWfPnz9dsVEJlRJ7V3zWxrxGXmyQhl5GdS8t2wjEDBzDS1qe3pmn7pyUXl6SzTp6Vv+jzhx1\/yE1\/vfDXOZ2xeUZOfTAqQL\/8h+Xpzz\/9uV+XlxgxZDjSKZ0YU6tQGZGndTfOif1ZE12ALa+va+\/c2axzePX1L8j4dlHp+Txo9uLZac9\/7MkXl6Tb\/rgtX0yav+ugt2z9\/uDX01xcQq8\/qdC597S9ae2MtW27tFTKNlx5OjGmVqEy4uzZs5M1rtU1kdFdcfTFEiHUy+StWw8qNzr3RZAIocG\/ThO0kQqV3Y2NzcRVEzPKLlOoVKjS6QcU85MYIXMo1pncwSj5qIzIKNa+ZrMNXn19TB7RuV63du3a\/FRH+GSsCMvK2ghPLiEzeuDgm0EYzwaGZzm4C5PCbNCH1zFg4P6V08qIlMCjGIDSA5Th1deBYRmY4eOpDlzcDkgpJXj1QL7Oo1nZlpzxvES16yyN9q\/udc30VRmRoeItBoUHdDfWSXj1zRgMFY5H8rRjRutbw5URnemQC5HSgChHfeAHmgq3zp3h6eVuVT7w1tOB9tHfdvqKfsnQ3\/aDoeccol30H3sIPFuVqzKiMMjr3HiLR2NSZXj1GA8W4ikPT\/fe0i9PEFZfLi\/7Log11pdKDXCw\/fXV3qTyRU+yADLA9dWuXfV+kYN+6cPYbS5NJDK0KldlREJZsz744IPqcO7KojK8+nYAXvFQPb7Sja+vXLu87P7rli1bkic98Y5T\/VCBBxKOSq5pkocMcEPVX50vXdAJPEex+ZMnQ6ty9TCixpiaFQHK8EMBjMRYjIa\/Gek8KW8A5RkUbqigq6urx1f3HJuGqq9f4sv7fJff5W10rcp1mBE1Hg4gsBloDTADh6PPkdyHpcML+TfffLPPlwT1cVRGpEwQBJRsAyI+B24gqfWuvmhb\/x577LHk++puFARfj+UMRrn+XBZuqKCzszOVGzcP9Yeqr2Z86XrNmjXJ7yaU5+hW5cpGDOPxjOiEd9x99935l5UGY0hCRWjGnwEXLVqUli9f3uNXNoQQoZUyrQfWJmtUyDNUqVBuwsRPqZABbqj6q\/NlQB5Yn9BkaFWufAOcB8RRouzE+mR2tGvHxssWL16cr37YgYaH8lYe6WadJzt+MkS\/+i\/lGYq8ySqE2cQBebih6KsZT7t1O1LjSDUbOAAABIJJREFUDn1wGjKQhUxAHq4Zj+yJzSoCZ9fGK6I8mJRRPM3xRsMuzO\/X8FLeiq9NlHIrL4\/Rtwv0r18g3y6+rfARnfRbAj1oS5bAy8M1g3yN366wt7cXgbf1b8agxAmVrmDEjJIqw5d0bgDoM4Qt61rN82qHZF7capuB0gl5+pJaenjKQHm1sx0drFu37uCv8ftdFYfuUuEUrwzfn9Amjjs0xwxav3598moFvxiAWWUGRnmkp0KeW4C9hbMjJb\/ItnHjxoNGtB4JYQ724i8PkirDqx+ooAzmZ7RcUMbD7DGr9QFKT2JoEwceDVogDwfk4fAqgXeoB3jgpZ732GXDa2vCRp2+4YG6ZnzROrO+\/vrr2GU48cQT809ja8czM7LxgVbf8PrUdwOdfx+WfPL60Je+0aMLQA\/XjEeJV6+MH9v0WBOFt\/AgqTLCwYJ3iDZPBrBixYr82gp\/mxubGAIZAO\/08x\/qhFuPpEp6j6Vsu4XjUiYK8UpMvbblpOFF1l9494DIoa0+\/QkJUcMaDacvaQmeJO3cuTPfIwr8eeedlx599NH8dQf3c\/VP\/rvuuiv\/lri+9GnXaczRrllqgvgSr7dB6pvx8MvPixsbQlENb2k4hTY9jAgxlBA\/2Mqo+jG7\/Y6qJzP1YwWDmkRSgN667CmGfAm8nRIi3PnNAfUU6wkI71P2lQSTQ55x8HKMEZaESwauK91NhPq5kYH0pS358SO\/1NFAqk\/HFUcm5d7A8hP3lHrjMXXqwW9sBQ\/jDZ3ADYsR64+xzHwhhyfaXqsHBKoDjxE+Svo6DcULUWiA2wlonP3MdPlmoG8yaEMmXl4qHV+GrbeNSVLHo42jguVImQx1urLMiE4AgdOmzmPChAnJiwiRg6zCrwkabYbFiGYzDzB4QgthwkIAj6vPdgJSojBibUZL0bxAXQnCrrJ6dI4uypSjP\/lm4Ftf6ANKb0bPQ8kt3wqQLWTAs9l+wiQxWXrj1xsPnk8+fIXfMlQPuRGtF9YN4YUgwk\/E8\/AyNEKKwXkoboA2DCtXrpStwFrIeypEk4wZan1UVe\/PcclMV+cJEV5kUNYfbzZxlANMvN6iRNBIhVHyk1HZRqb0GHeQ8BYyQwZ0JfTGQ+ikv5BVG5PLJJNvuxGFL6GE2wMbF5sVuygd2jwYhDp0vEyMV2+GwalD88gjjyRrlfAIN2vWrMR76kq11lGg0OhbXO+9917+iWdK8ySKsbS3qzR4ctT7QyNkhWLQAMaePn16\/hV+5d7AhPFrksarL0czZXgyhHxXXXVV4m3N+KDVps7DBPPEJnQjrOIZPNpqRIoRQrh8gDJ8dEhJntpEvVAadYwZeDRoS5wZCbRRh0a9wUeokT7++OP5D5agKes+++yz\/AOxwqw+tY3+tEMLXwLZheTwsOgfDf4hgzJa48VTqgyPL\/7wS5YsybLpW72opB4dgNMWrVQZHj0cwCva8M62GlFnIwl4ohDJM4AZbqaHAlqV1ayfN2\/eiPvzg8bnZcJRbcTwFLMXlDO7VQOiY3QeJ1UeKWB8PPv\/AQAA\/\/8mqBKxAAAABklEQVQDAMAYWM+ro3\/dAAAAAElFTkSuQmCC","height":84,"width":140}}
%---
%[output:287c08e6]
%   data: {"dataType":"image","outputData":{"dataUri":"data:image\/png;base64,iVBORw0KGgoAAAANSUhEUgAAAHEAAABECAYAAAC2ydrOAAAQAElEQVR4AezcBZiVRRcH8DPYjVjYYHcHNnYrduva3d1gN3YH2N2dYHd3Y7drt377G56X53rdveyyBfvd73G47\/vOzJkz539qYr9OXbp0+adaRmwZdIrq\/0Z4CVRBHOEhjKiCWAWxA0igA0yhaolVEDuABDrAFKqWWAWxA0igA0yhHkvsALP6P5tCFcQOAHgVxCqIHUACHWAKVUusgtgBJNABplC1xCqIHUACHWAKVUv8vwGxA0y0I09hmC3x2GOPjccee+xfZeDAgbHuuuu2mbzOPvvsesfDA17K+dt5552bxVv37t3juuuuy8UzesbwOzTCDfE6tH7l9f3794977rknFlxwwSFVwwwiCr\/\/\/nv07ds3FlpooVyWWGKJuPrqq1W1eqFEM888c8VxHnzwwczXhhtuGJ988kmsttpq\/5p8xc6NqDzttNMyfb+VmjeG10r9h1bXyQAD6yzo1FNPHWJVnmkcLStHfWgEi\/pyayi0tfh+xRVXhHGNs+iii2btNp6Cp4KOZ9+Ughe0Fl988Rh11FFj9913D+9F+\/p+33vvvRgwYECMPfbYscACC0ShzcZGV3\/Fs1KMgxaN9+776aefHqOPPrrPuRR9\/PpQzE1bxXelPl7rmxca9fHme30FDTLMlkgYv\/zySxQaO\/\/88+dJszJ1O+ywQ300GvxmMjvuuGM8\/vjjWVNZxNprr\/0v14duTU1NrLXWWrH11lvHuOOOG7vttltcfvnlYdImj06PHj1Cf3UGxAvN963wBN7VNaUAFLC8yOeffx74Q5MMvv\/++9hnn32CyzQeXsmCgPWrbxxgm0cx5zfffDNb\/pNPPpn5L+WV8M0LzfLx0DZGwdvQ5oa3DKIBnnnmmaCxP\/74YygGHzRoUKhDuL6CAEugdYpJajfvvPP6CTQ9XH\/99ZnOyiuv7DWXt99+O49n8pNNNll2d0888UQY1\/hTTDFFbucfoK655pqx7LLLxmabbeZTkwowevbsOWReOhvDWJ5L+SUDvFEq4+Lt\/fffz2Hiqaeeiq+++kqX\/xQWTh7FnPGJX3MqbYyX6aabLtNBz3gAM84qq6ySm5bylj9U+Ac+GcQKbSpWIUCbaLOCcR26du2aQaME3iuVqaeeOrvFGWaYIbvzk08+Obs9NMTX9+sEqD+BUhRa7L0xpejDuieccMI477zzolyo6BgLAIVC6ud9ookmUt2oUqp0lTpMPPHE2esACoCV2ja2rlkgNjTIZ599loEBUENtiu+ApgzcD0UoSqEQfn0DhD7cEDfreWiFe9RXqZR04RcPpQqp\/UMPPZSH4N5YUH5p4J+PPvooz3mSSSZpoMXgz1988UVw142hObjH0P9tFRALl1K4Ka6QZt92223\/4YhlyBy5E65VLGRxfpXiWWwANGED\/j+EmvGhlF9gSXgUAscbK5YnKJ7rG4prZl3zzTdfruYxJB3lCsf6uGt00DMeV2+cW2+9Nfdt6j\/DDGKlgbjBM844I1gNEPx6972+fr17987ayZUK9CwIaIpn39Dhcm+++ebsEgvBc4EEVh\/dxn7D17XXXpsTKhYvHh533HE5ZuNNHDQOrwCo+uhSRu66W7duOSxwyWiiXc7rvvvum5M+NI2H3l577ZXH89zU0glBrsNgOmO0CMgY8+ybutJS3q+0zjN66Ja7suK7\/toptFOWqq1SWufZt6IAVp+Cju\/a+FaUoq78e1FvPuZlfsU3dNFSSutKeZOYKXj1vejjF51iXDSU+r4XPPnVRinooVEfb74XpbQeDTJuFUssBqz+to0EqiC2jZxbdZThDsQtt9xyyIRLn32s9D6sdeV0h5VOpX5NGUPbppZ2B9HkJS1F2WqrrXJi4L30eWjvldpWqiunW6ntsNY1ZQxtyaQpQLY7iBdccEHemhPgq2XwQQKZjFAgNoXZatv6JdDullg\/W9WvTZFAS4LYlHGrbVtQAlUQW1CY7UVquAKxc+fOceaZZ8Y222zTXvKIkUceOWabbbbAS0sxsfzyy4ftuJaiV05nuAGR0I4\/\/vgYZZRR8tldOaNt8W5v9sILL8xXTpyB2pPFV3PG1n+dddaJPn36tBqQwwWIY445ZhxzzDHRqVOn2HvvvWPGGWeMXXfdNbbYYot88l9TUxMTTDBBrLDCCuGZYFhMQ++V2laqsy\/phMTe6S677BJTTjllnH\/++bHddttlyywdsxId\/AHeKYWrLug4szzqqKOiW90GubpFFlkkKIoD4cMOOywuvvjiuPPOO4PiTDrppJo0ugwXIP7888\/x1ltvZVdGY03E6Teh7rHHHkGT3clxZQKITguOOOKIDHjxftlll8V+++0Xa6yxRpS3rVSHjisYvXr1yqcus8wySxC880Gb3IS\/8cYb5wPlxtI555xzYskll8x3f+6999547bXXYqyxxoqpppoqAMZdU9Abb7wx0+3Zs2e4HuNUY9ppp83XZBqNYF3DTnWlXf+jtSzRAvfPP\/+MmWaaKX766afw7eOPP46\/\/vor\/v7770gpBbC\/+eabGG+88bLAgeVA13vXrl3zcda33377n7aV6nr06BHnnntu1NTU5CsiDnUp0IknnhieL7300jw+y2sKHR4lpZQvVs0555zhbPLFF1+M8ccfPysJnh06\/\/HHH\/Hpp5\/G5JNPnq0Q4ELKQQcd1Ghc2g1E4DmqcebmMJRmikcuLUlu3Cpz+u0AlRv79ddfs5DNrDjTW2mllcI9FSD7rtD48rb\/\/POPqmwN5XVos3YuzCH0l19+ma9PAMxVCge7r7zyShB2JToGMAfniKONNlr88MMP2fJcwPrtt9\/CgTga7777blY29Fm8eY400khZWT3fcccd+WrLOOOMg2SjSruB6GYYyxLXuM+FF144W9qmm26awRIfgOPk+8Y6t+NKgxnZWzzrrLOCBVIEbqsA2vstt9yShVTeFgCsqpwOHgjd7TzKYX\/0nXfeiTHGGCNft3AojO4ll1ySx2yIDn5YEH64Rrfz3A8S54HUrS4WcpU8DW9hLIfPlMec9L3ooouiS5cu4UbEI488YgqNKq0MYsM8mIyYw4W6dkFLp5lmmtzBJJzmsxIazR2ddNJJ2ZKAyvpOOeWU3Pa7774LrufAAw8MAuYWuVkWWbQ95JBD8k03qX45HYBx3+KU+IieWHzooYeGuMgaAcFbVKKjDkOSGeNKVNwxYvkAWmqppUIoqK2tjemnnz4ryeuvvx7u3KaUcka+3nrrhfhLYdxgQK8xpc1BxDTNfv7554dkahgFIg31bALcGFC4W4JkuYQslrjQBFjXJsQY7zR9\/\/33z\/FQolLalpWfcMIJ4V6LOy\/o63fkkUdm67\/qqqvi66+\/zrfDgcetDRo0KFjltttuGxRNW9aJrvjlOgUPgh9ZJ1eKDivkKmWekhgKQEnMz404Vv\/yyy8HF0tpZae8Tr9+\/UJytf766+cslRwaW9oUxI022igIg0Bpm2ySEMQirgXTEhx1UvDa2trYfPPN84RNfsm6jC+lpFmIXRIDgiUQggL60UcfHbSfsrz00kvx4Ycf5vhEgCxbggJkMSellJcu6HLZAJx11lnjmmuuCS4bf5tsskngQ4Jl2bHTTjvFCy+8ENz2Bx98kGMykGefffa8JGLZPIwrF\/rjC7CUUnJTeAhAChfCyVxzzZXnNKz\/tCmI999\/f3ZR7nMCco455giCm3vuucM32m2NCBi32mSHbsmxRDGEFXFRYosbdIsttlheW3rffvvtw2YBtyauUBhJBsGxKPdR0KEshEqYLAaY3eriFYsDPG\/ASnmL5ZZbLtxhwadYikcCX3rppbPbs9Rx54YyATWllHd7WCqFSinlzYvaOmUEMuumAGKkd4qCRq9evbIXGCFAlEqbMA0WJ6TxwJId0kqCc\/WPVRC4a3y0GhDcp8zu1VdfzSk\/QXG1b7zxRk7j0dMPPc9cJqWxxqQINXVLCDGIRXsHJC9gTCBLjmS7BKwPwbNcFm+pQyH0eeCBB7J7pQRPP\/10Xts6xKVgKQ32EsZQeBRz4DYpAAABaSwWa3vR3GSwpZe2mgpmq1tiz7qFrAysYOyuu+7K6zxgEratLnVckrhE62WMBMbq\/DGLd+6MxbBIYHKh29XtpLAm\/cUcfyWVUsrLgdVXXz1WXXXVDDjLltAYi4WgYfniGW2bCJIYPBhDX5ZHYYAMTHXGMoZ3YHPDKaV8Y50Fo0uJ8E4pKYM5yj7RkzBRhptuuiluv\/32vD6U4OG\/OaVVQSRkOzB2Org5YLIsSY0MzTNhiokmyTJM2uTFNYLyfOWVV+bskgV17949WC4ro+1cJ1C1905ghM+Cnn322RgwYEAASyykJBbhrEEfwAMRL7JK9YQJfL\/G00aiwzLxYw4UiFKxRu3EPa4fLymlvOZjYawNv\/qgYwNDcmU8MZP1+btFNJpTWhVEwredZgFPiP379w+JyzzzzBO2twiNldDwhx9+OAiJltNqsYrwxTBrONot06PhborbafHNu+0s7bktMZVCGA8wNJ8VoYm+DQUxmGvXn5ujAIROyJSIMmiLFiVLKUXnzp3zItySh9Vyk8ZWgMkCfQMc0M3JPI3DHUtkDj744LAWxDsFw0tzwCv6tjiIBLHnnnsGDZMoSFZoKiFgnLuyIUxr\/SWRbwRlDSdmEbYr\/QRvzQZIAlEIidCtCQnOAhuwBC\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\/DhcdpxEOezQSK4oDLptWZoMorWedaD9S\/GB5Um\/xROxQKDnLgmZVWlLoM7cCNhE3WYjMBYBFOd49lutuViHNhIPcQgN7o3guE5KIuFwXcOSgtURsDUgeoTHHXNxXDnw8Mf9AsqlZKCIa2gbs8houU7Wp47bxK892WJOrNZcCrdqLArE3cumWaJvbV2aDCI3wq2xKrsUYoxnuxGEx\/1wbybkl1YXv9J4rpMQCZxwCIqbkkk6mQciDSc8fSkE12wMLluGKSsFnoRKm1J+xDVteQcgi9msmUukSFy45MtepmRH4kI5gG5N6D4OBQOUcbSnsGhQJq4ekCmlkFjp29aglY\/XZBCBQ+sIymVY7oabo\/Wsz+Y3sBSuikAMKn4QGq0HHlfJilmDOMNFilv6iI2EDyi0AYkG9+mEH03rP\/9neIUFF\/ywSmNzfdpREMkRF0oZuFPjWazjgTJZG953331hgc4dipus3Y01gPEU3lk1PgogbSdq71t7lv8BAAD\/\/6WcVN8AAAAGSURBVAMAPAXxMVYtPloAAAAASUVORK5CYII=","height":84,"width":140}}
%---
