
CREATE PROCEDURE [USP_SC_U_InterviewAttendeesTxn]
-- =============================================
--Author		: Vishakha Thorave 
--Created On	: 13 July 2022
--Description	: To update Attendiees Meeting Confirmation and Decline Status
--Parameters	: EXEC  [USP_SC_U_InterviewAttendeesTxn]	
-- =============================================
-- Add the parameters for the stored procedure here
@InterviewID INT = 0,
@InterviewDetailID INT=0,
@HiringManagerID INT = 0,
@RequestedStatus INT = 0
AS
BEGIN
	BEGIN TRY
	    SET NOCOUNT ON;

			UPDATE InterviewAttendeesTxn 
		    SET IsConfirm= @RequestedStatus  
			WHERE ClientHiringManagerID =@HiringManagerID
            AND InterviewID=@InterviewID
			AND InterviewDetailID =@InterviewDetailID

		SET NOCOUNT OFF;
    Select 1
	END TRY
	BEGIN CATCH
	 Select 2
		EXEC uspErrorHandling;
	-- ROLLBACK TRAN;
	END CATCH;
END;

GO

