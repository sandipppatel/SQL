CREATE FUNCTION [dbo].[Udf_GetFirstDayCheckListProgress]
-- =============================================
-- Author:		Surbhi Yadav
-- Create date: 9/25/2020
-- Description:	Get Firstday Checklist Progress
-- =============================================

(@CommunityMemberID INT , @TabID INT) 
RETURNS NUMERIC(18,2)
AS
BEGIN
	

DECLARE @TotalCheckList INT = 0,
        @TotalAttempt   INT = 0,
		@Progress       NUMERIC(18,2) = 0.0
		
		IF EXISTS
         (
             SELECT 1
             FROM CommunityMemberMaster WITH (NOLOCK)
             WHERE CommunityMemberID = @CommunityMemberID
         )
		 BEGIN
              SELECT @TotalCheckList = COUNT(1) FROM FirstDayCheckListMaster WITH (NOLOCK)
			  WHERE CommunityMemberID = @CommunityMemberID AND FirstDayTabID = @TabID
			  AND IsActive = 1

			  SELECT @TotalAttempt = COUNT(1)FROM FirstDayCheckListAssignTxn CLA WITH (NOLOCK)
			  LEFT JOIN FirstDayCheckListMaster CLM WITH (NOLOCK) 
			  ON CLA.FirstDayCheckListID = CLM.FirstDayCheckListID
			  WHERE CLM.CommunityMemberID = @CommunityMemberID AND CLM.FirstDayTabID = @TabID
              AND CLA.Answer > 0 


              SET  @Progress = ((@TotalAttempt* 100)/@TotalCheckList)

		END;
		RETURN @Progress;
		
END

GO

