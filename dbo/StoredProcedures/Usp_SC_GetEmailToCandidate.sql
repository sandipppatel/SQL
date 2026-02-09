
CREATE PROCEDURE[Usp_SC_GetEmailToCandidate]
-- =============================================
-- Author:		vishakha Thorave
-- Create date: 23/3/2022
-- Description:get GetEmailToCandidate by Id 
-- 	Parameters	:	Exec [Usp_SC_GetEmailToCandidate] 17472
-- =============================================
@ID INT=0 

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from	
	SET NOCOUNT ON;
	
	 select * from EmailToCandidate where EmailToCandidateID = @ID
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

