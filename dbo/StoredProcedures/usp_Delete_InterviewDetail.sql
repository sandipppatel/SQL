


CREATE PROCEDURE [usp_Delete_InterviewDetail]
-- =============================================
	@InterviewDetailID INT = 0 
	,@InterviewID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		delete  from InterviewDetail where InterviewDetailID=@InterviewDetailID

		exec usp_GetAll_InterviewDetail @InterviewID
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

