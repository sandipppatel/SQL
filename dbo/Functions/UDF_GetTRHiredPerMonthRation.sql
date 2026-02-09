




CREATE FUNCTION [dbo].[UDF_GetTRHiredPerMonthRation]
---- --=============================================
----	--Author		: SANDIP PATEL 
----	--Create date	: 30-10-2018
----	--Description	: Calculate the Hired per month ration by given date range and this ration is for specific Recruiter.
----	--Parameters	: Select dbo.UDF_GetTRHiredPerMonthRation('2018-1-01','2018-10-27',1330)
---- --=============================================
(@StartDate Datetime = NULL--'2018-1-01',
,@EndDate Datetime =  NULL--'2018-10-27',
,@UserID INT = 0 --1330,
,@HInM int = 1 ------  1 hired per month, If we require 2 hired per month, then you can pass 2
) 
RETURNS Numeric(5,2) 
BEGIN
DECLARE @RVal Numeric(5,2) = 0, @WDays Numeric(5,2) = 0;

IF [dbo].[UDF_GetWorkDaysRemoveWeekend](@StartDate,@EndDate) <= (21/@HInM)
    BEGIN
	   SET @WDays =1.00
    END 
    ELSE IF [dbo].[UDF_GetWorkDaysRemoveWeekend](@StartDate,@EndDate) > (21/@HInM)
    BEGIN
	   SET @WDays = CONVERT(Numeric(5,2), [dbo].[UDF_GetWorkDaysRemoveWeekend](@StartDate,@EndDate)) / CONVERT(Numeric(5,2), (21/@HInM))
    END	   

;WITH CandiStatus as (
SELECT  MS1.*, OAM1.HiringStatusID
											 FROM dbo.Selection S1 WITH (NOLOCK)
											 Inner JOIN dbo.SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = S1.SelectionID
											 INNER JOIN dbo.MultipleSelection MS1 WITH (NOLOCK) ON s1.SelectionID = MS1.SelectionID
											 left JOIN dbo.OfferAcceptedTXN OAT1 WITH (NOLOCK) ON OAT1.MultipleSelectionID = MS1.MultipleSelectionID
											 left JOIN dbo.OfferAcceptedMaster OAM1 WITH (NOLOCK) ON OAM1.OfferAcceptedID = OAT1.OfferAcceptedID
											 left join dbo.UserMaster UM1 WITH(NOLOCK) ON UM1.UserID = Ms1.UserID
											 WHERE MS1.ActionTaken  IN (7) 
												AND OAM1.HiringStatusID = 2
											     AND EXISTS(Select 1 from dbo.MultipleSelection MS11 WITH (NOLOCK) 
												Where Ms11.ActionTaken = 3 and MS11.SelectionID = Ms1.SelectionID
												    and ms11.UserID= @UserID 
												     and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@StartDate, MS11.ActionTakenDate) AS DATE)
																AND CAST(ISNULL(@EndDate, MS11.ActionTakenDate) AS DATE)
												    )
) 
Select @RVal = CASE WHEN Count(1) = 0 then 0 else  
		  CONVERT(Numeric(5,2),(Count(1) * 100) / (@WDays )) END from CandiStatus
Group by HiringStatusID 
  
RETURN @RVal;

END

GO

