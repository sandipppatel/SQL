

CREATE PROCEDURE [Usp_SC_U_InterviewCancelRequest]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 08-AUgust-2022
-- Description	: Insert or update Interview Meeting Request
-- Replica	    : exec Usp_SC_U_InterviewCancelRequest 2206
@InterviewID int = 0
,@InterviewResultId int = 5 
,@InterviewDetailId int = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;			 
		  BEGIN
			UPDATE InterviewDetail
		        SET
                  InterviewResultID = @InterviewResultId
		     WHERE InterviewID = @InterviewId and InterviewDetailId = @InterviewDetailId   
		  END
		Select 1
	END TRY	
	BEGIN CATCH
	     Select 0
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

