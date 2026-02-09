

CREATE FUNCTION [dbo].[UDF_GetTROfferAcceptanceRation]
---- --=============================================
----	--Author		: SANDIP PATEL 
----	--Create date	: 30-10-2018
----	--Description	: Calculate the Offer acceptance ration by given date range and this ration is for specific Recruiter.
----	--Parameters	: Select dbo.UDF_GetTROfferAcceptanceRation('2018-1-01','2018-10-27',1330)
---- --=============================================
--Declare 
(
@StartDate Datetime = NULL--'2018-1-01',
,@EndDate Datetime =   NULL --'2018-10-27',
,@UserID INT =  0--1256
)
Returns Numeric(5,2)
BEGIN
DECLARE @RVal Numeric(5,2) = 0;
WITH CandiStatus as (
SELECT  MS1.*, OAM1.HiringStatusID
											 FROM dbo.Selection S1 WITH (NOLOCK)
											 Inner JOIN dbo.SingleSelection SS1 WITH (NOLOCK) ON SS1.SelectionID = S1.SelectionID
											 INNER JOIN dbo.MultipleSelection MS1 WITH (NOLOCK) ON s1.SelectionID = MS1.SelectionID
											 left JOIN dbo.OfferAcceptedTXN OAT1 WITH (NOLOCK) ON OAT1.MultipleSelectionID = MS1.MultipleSelectionID
											 left JOIN dbo.OfferAcceptedMaster OAM1 WITH (NOLOCK) ON OAM1.OfferAcceptedID = OAT1.OfferAcceptedID
											 left join dbo.UserMaster UM1 WITH(NOLOCK) ON UM1.UserID = Ms1.UserID
											 WHERE MS1.ActionTaken  IN (7) 
											     AND EXISTS(Select 1 from dbo.MultipleSelection MS11 WITH (NOLOCK) 
												Where Ms11.ActionTaken = 3 and MS11.SelectionID = Ms1.SelectionID
												    and ms11.UserID= @UserID 
												     and ms11.ActionTakenDate   BETWEEN  CAST(ISNULL(@StartDate, MS11.ActionTakenDate) AS DATE)
																AND CAST(ISNULL(@EndDate, MS11.ActionTakenDate) AS DATE)
												    )
), CandiHiredRation as (
Select HiringStatusID, Count(1) HiredCount from CandiStatus
Group by HiringStatusID 
)
Select  @RVal = CONVERT(NUMERIC(5,2),((CONVERT(NUMERIC(5,2), ISNULL([1],0))+CONVERT(NUMERIC(5,2),ISNULL([2],0)))/(CONVERT(NUMERIC(5,2),ISNULL([1],0))+CONVERT(NUMERIC(5,2),ISNULL([2],0))+CONVERT(NUMERIC(5,2),ISNULL([3],0))))*100)  from (
select HiringStatusID,  HiredCount  from CandiHiredRation
)as CandiPvt
 Pivot
(
    max(HiredCount) for HiringStatusID in ([1],[2],[3])
)AS X

RETURN @RVal

END

GO

