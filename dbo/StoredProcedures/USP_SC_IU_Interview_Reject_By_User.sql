
CREATE PROCEDURE [USP_SC_IU_Interview_Reject_By_User]

/*
Author		: Haresh Kyada
Created On	: 06/24/2022
Description	: reject interview if candidate submit timeslot

*/
@InterviewID INT = 0,
@InterviewAppeal INT = 0,
@InterviewDetailID INT=0
AS
BEGIN
	BEGIN TRY
		
		
		UPDATE InterviewDetail SET InterviewAppeal=@InterviewAppeal
		WHERE InterviewID=@InterviewID AND InterviewDetailID=@InterviewDetailID

		UPDATE InterviewMaster SET InterviewAppeal=@InterviewAppeal
		WHERE InterviewID=@InterviewID

		Update InterviewTimeslotTxn SET IsActive=0
		WHERE InterviewID=@InterviewID AND InterviewDetailID=@InterviewDetailID

		SELECT @InterviewID;		
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;	
	END CATCH;
END;

GO

