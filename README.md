# French-Motor-Pricing-Model
An exploratory analysis of certain risk factors in the FREMTPL2 datasets that leads to a GLM based pricing model.

Hello! Welcome to my project. To start with, I'll give a detailed explanation of each of the variables.


## FREMTPL2FREQ
**IDpol**: Show's the ID of the car insurance policy.


**Claim Nb**: Show's the amount of claims that the policyholder has incurred.

**Exposure**: Show's the risk of loss for that policyholder. Ultimately used in the frequency model.

**VehPower**: The power of the vehicle. I assumed higher powered vehicles examples would be sports cars that could reach high speeds and lower powered vehicles would be  a golf cart.(Extreme example, you'll see why)

**VehAge**: The age of the vehicle in years.

**DrivAge**: The age of the driver of the vehicle.

**BonusMalus**: An experience rating factor that adjusts a driver's premium based on their previous driving record. I treat it as a categorical variable with different bands for this reason. 100 is the baseline number for a new driver with no claims accrued. For every claim free year, this number goes down by 5 percent, reaching a maximum discount of 50 percent after 13 years. On the opposite end, each accident increases this number by 25%, capping at 350. 

**VehBrand**: The Brand of the vehicle. Possibly anonymized.

**Area**: An area scale variable, where A represents the most rural area while F represents the most urban area.

**VehGas**: The type of gas that the vehicle requires, can either be regular or diesel.

**Density**: The Density of the area in which the policyholder lives.

**Region**: The Region of the area in which the policyholder lives.

## FREMTPL2SEV

**IDpol**: Show's the ID of the car insurance policy. Same as the frequency dataset.

**Claim Amount**: Show's the amount of the claim that occurred. This dataset only contains policy IDS where claims occurred.

## Exploratory Analysis

We will start this off with a preliminary pure premium calculation. We use a left join to match the severity entries with their respective claim numbers. We use the average claim amount as severity, and ClaimNb/Exposure as Frequency.


<img width="304" height="118" alt="image" src="https://github.com/user-attachments/assets/77f3bd88-2572-4477-b805-1b5df17b9cea" />

Then, I want to see the behavior of the repeat offenders. So I will filter for policyholders who have claim numbers higher than 1.

<img width="273" height="121" alt="image" src="https://github.com/user-attachments/assets/fe050299-b5b7-4213-acff-d3227274b8bc" />

It's also a good idea to validate the claimNb column and make sure it is accurate. So I'll compare that variable to my own.

<img width="149" height="117" alt="image" src="https://github.com/user-attachments/assets/6c7d21ee-adae-420c-a2ac-e2b35a3ea1a7" />

Alright, now let's officially start the exploratory analysis.

With this next query, I can see the highest claim amounts and the details of these claim amounts. It's good to see now as these troublemakers are going to be a strong influence on the rates of people with similar characteristics as them once the GLMs start running.

<img width="718" height="118" alt="image" src="https://github.com/user-attachments/assets/0bc5804f-3896-4cfb-a387-6802e822d20c" />

Interestingly enough, based on their bonusmalus, the highest claim amounts come from new drivers with no prior claims history.

Now, who tends to rack up more claims?

<img width="206" height="116" alt="image" src="https://github.com/user-attachments/assets/47bf011a-8ecf-45e4-97ae-d3dc0ab5b44d" />

Younger new drivers tend to have the most severe accidents, while drivers in that age 50 range tend to have the highest frequency of accidents.

At the moment, I've been looking at a more individual level. Let's run a query to group people together.

<img width="194" height="118" alt="image" src="https://github.com/user-attachments/assets/6c2ec5eb-431c-440d-8db5-ceeb2431882f" />

So far the data tends to be consistent with previous findings when they are grouped together. Also, the data here is also affected by outliers. Although it is still true that younger people tend to create outliers in the severity direction while that 50 age group tends to create outliers in the frequency direction.

Now let's analyze vehicle age.

<img width="206" height="121" alt="image" src="https://github.com/user-attachments/assets/35ed78b0-6ec8-4131-91b4-a71d25610e1a" />

Vehicle Age is more consistent. Newer vehicles tend to produce higher frequencies and severities but after 4 years, vehicle age tends to be nonlinear. Could be attributed to outliers.

What About Area?:

<img width="128" height="92" alt="image" src="https://github.com/user-attachments/assets/6dc24cfb-15c1-4df2-afb4-32b1803962a7" />

<img width="113" height="91" alt="image" src="https://github.com/user-attachments/assets/e09617ee-f7cf-4ca2-a4d0-0517cf71a27c" />

There seems to be more of a median effect here if that makes sense. Essentially, Areas C and D lead the pack. In general terms, the slightly more rural and the slightly more urban area is where frequency and severity tends to peak.


Now what regions tend to be the culprits?:

<img width="341" height="116" alt="image" src="https://github.com/user-attachments/assets/e20afbb3-8714-4dc3-a9e9-dd8c3cf34b0f" />

Regions tend to have a linear affect on frequency and severity. Density is less linear, although lesser densities do have tendencies to produce less and higher densities have tendencies to produce more. Thus for the regional variables, region will have the highest pooling effect of the three in my eventual pricing model, followed by area, then by density.

What about vehicle power:

<img width="215" height="116" alt="image" src="https://github.com/user-attachments/assets/7397cbdb-ee01-42e3-a5b1-bb0a293dd531" />

Vehicle power has surprisingly linear behavior. Although it isn't completely linear in behavior, you can make an assumption that higher powered vehicles actually produce the lower claim amounts and have the lower number of claims. My assumption here would be that higher skilled drivers gravitate to these higher powered vehicles and thus are less likely to get into extreme accidents or accidents in general.


What brands are the culprits:

<img width="209" height="150" alt="image" src="https://github.com/user-attachments/assets/0358350e-832c-4f2e-85c6-6becb1560902" />

B2 is the most riskiest brand and B14 is the least riskiest brand.

Now, what about gas type?:

<img width="208" height="41" alt="image" src="https://github.com/user-attachments/assets/03baf642-27f6-4c7d-a0bf-3c6d4cd769d1" />

In terms of frequency, the gas types are almost identical. But in terms of severity, regular gas actually beats diesel gas by a significant amount.

If we separate the variables into three categories, age, car type, and location, what can be ascertained? 
My assumption is that the car type variables(brand, gas, and power) have some predictive power.
Simply because power could be an indicator of driving skill, thus higher skilled drivers are less costly and gravitate to higher power and vice versa.
Brand is another thing, maybe certain types of drivers gravitate to certain brands. Gas is possibly the weakest variable for predictive power however.
Location has high predictive power, as drivers will be exposed to more risks at certain locations that make them costly to insure.
DrivAge is very polarizing, as younger drivers tend to score high on severity while older drivers tend to score high on frequency. However this isn't completely linear.
VehAge is actually pretty consistent for frequency, newer vehicles are more likely to get into accidents. Severity is less linear.
DrivAge and BonusMalus may end up being the stronger predictors, as DrivAge does a good job of differentiating risk types and bonusmalus seems to be the highest predictor of accident likelihood and severity as it is quite literally a historical variable that accounts for this.

But as such, these findings will be tested in due time.

It's time to prepare the data for the model. We are going to group the policies together in one table. Whether they have claims or not. Thus we will be keeping all the rows from the frequency table even if they don't have a match. The opposite approach was used in the exploratory analysis to determine the behavior of policyholders who accrued a claim.

<img width="643" height="145" alt="image" src="https://github.com/user-attachments/assets/d3022603-0054-4bc5-98de-9733311ae5ad" />

## Pricing Model
I export the data from SQL as a CSV and then port it to R. In R(I could've done this in SQL too but I actually forgot to) I turn BonusMalus into a categorical variable. Very similar process to how I turned DrivAge into a categorical variable. Also notice that there is a code to turn \N code into the 86-99 age group. This isn't necessary and rather an oversight I made. I didn't know that age 100 policyholders were in the data, so when SQL did the conversions, it turned these policyholders into null age groups. So I fixed it later once I found this out and turned them into the 86-99 age group, even though they fall outside this range. In the future, I'll just use an else statement. The fix is already in the SQL code so if you want to replicate the project, you don't have to do the replace null if you export the data from SQL.

After factorizing the necessary data, we separate the data into a training set(80%) and a validation set(20%). I then train the frequency GLM model on the training set. Since there are a lot of policyholders with no claims and claim number is nonnegative, a Poisson GLM with a log link is perfect for this. We use exposure as an offset in the GLM.

For this regression, it is very important to understand who is represented by our intercept value. This policyholder is an 18-25 year old. Their bonus malus is 50. They drive a B1 Car. Their car requires diesel gas. They live in Area A, the most rural area. Their region is Alsace. The coefficients for each output is what happens when you account for that group while holding everything else constant. So if you wanted to see the effect of a 26-35 year old, you'd actually exponentiate by the coefficient to see the multiplicative effect of the age group while holding the rest of the information constant since this is a log link regression. In a normal regression, you'd just add the coefficient of the age group or categorical variables in general, while adding quantitative variables by multiplying the coefficient times the amount of that quantitative variable. A log regression is actually a snapshot of the likelihood of the event happening, with a higher coefficent meaning a higher likelihood.  With all that in mind, that's how you interpret the coefficients I'm about to show you. The full regression results will be uploaded. A sneak peek is here.

<img width="455" height="428" alt="image" src="https://github.com/user-attachments/assets/f2fb7bf6-59c5-41b5-bb32-6fae6c0b51cb" />

I did backwards elimination for both models. For the frequency model, everything became statistically significant after I removed density. For the severity model, a lot of variables were statistically insignificant in the joint variable test, but I ultimately elected to keep them because multiple variables were individually significant, and I personally felt like the more differentiation between policyholders, the better. Because of how claims work, I used a gamma model with a log link for the severity, with the added condition that a claim has had to happen, using the claim number as the weights for the severity GLM. So for severity, I also just removed density. On the frequency model, the results were surprising. 26-35 year olds had the lowest frequency while 86-100 year olds actually had the highest, beating out the group that I predicted to be the highest. Of course, this could be because our baseline customer has a lot of characteristics, and I probably can't see those differences unless I added other coefficients instead of just seeing them individually. BM_Group is very consistent, the higher bonus malus, the more frequent your accidents. But that's actually pretty obvious. Higher Vehicle Power(treated as a quantitative variable) actually increases the likelihood of accruing a claim, also atypical to my prediction. Higher vehicle age decreases the likelihood of accruing a claim, similar to my prediction. Brand B11 has the highest likelihood out of the brands. Brand B12 has the lowest likelihood. Regular gas has lower frequencies. Area is linear, the more urban the area, the higher your frequency likelihood. The region with the highest frequency is Limousin. The lowest is Midi-Pyrenees. 

Severity for age-groups is as expected. Our baseline 18-25 year olds have the highest expected severity while 86-100 year olds have the lowest. For BonusMalus, new drivers actually have the highest severities, even beating out those with previous claims. Weirdly enough, the 76-99 BM group beats out those with previous claims as well. VehiclePower also has the same effect on severity. VehicleAge has the same effect on severity. Brand B13 has the highest expected severity, while Brand B6 has the lowest. Regular gas has a higher expected severity. Urban areas actually have the lowest expected  severity, while our baseline rural area has the highest. Anything in between is non-linear however. The Champagne-Ardenne region has the highest expected severity while the Franche-Comte has the lowest expected severity. Because of how regressions work, the analyses should be taken with a grain of salt since they are looked at while holding the other baseline variables constant. Essentially by adding the 26-35 coefficient, you are comparing a 26-35 year old with a bonus malus of 50, a B1 car, with diesel gas, etc, to an 18-25 year old with those same characteristics. But it's still good to do this analysis to understand the behavior the pricing model will take.

<img width="432" height="283" alt="image" src="https://github.com/user-attachments/assets/c9a5feec-88a5-492a-ba0f-d73a756dc0b5" />

We will now use the models on the validation set to ascertain accuracy. Summing the predicted number of claims over the actual number of claims and the predicted claim amount over the actual claim amount gives us a ratio of(approx) 1.015 and 1.07 respectively. Meaning that my model predicts claim numbers about 1.5% over the actual and claim amounts 7% over the actual. Meaning that the trained model actual has pretty good accuracy on the validation set. In addition, the gain chart based on the validation data shows that the model classifies risk adequately.

When we do the predictions and checks for accuracy on the actual data, it's even more scarily accurate. The frequency predicts lower than 1 percent higher than the actual data while the severity predicts lower than 1 percent below the actual data. Of course, you can say this is due to overfitting, and a better test of real world accuracy would be to test this on unseen data. But this also means that the pricing model is working as intended, as I wanted to do premiums based on these customers. Although testing it on future data could be an idea for a future project if I could get my hands on that data. The validation approach though proves that the training model can work on unseen data pretty accurately though. 

The dffs_revisedfreqsev table includes the final prediction of premiums for each customer, and the final prediction of the gross premium, with a 15 percent profit target and a 25 percent expense target. The pure premium is what was ultimately used in the ratio tests.

## Motivation

I wanted to get a feel for the pricing process, as well as the training, validation, and testing methods introduced to me in the ISLR. I read through the required sections for SRM once and I wanted to put the strategies in action. I also just wanted to get a better feel for R and practice with SQL. I feel like the mistakes along the way actually helped me to figure out Rs capabilities, as normally I would've defaulted to using SQL for some things that I ultimately did with R. I learn a lot from the hiccups and mistakes I have along the way. But that's what I ultimately set out to do. Ultimately, I enjoyed this process because it reintroduced me to things that I have learned before but never really applied, and it helped me get better at things I could work on. But most of all, thank you for engaging with this project. I really appreciate you.
