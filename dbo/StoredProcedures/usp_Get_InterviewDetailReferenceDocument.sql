

CREATE PROCEDURE [usp_Get_InterviewDetailReferenceDocument] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get usp_Get_InterviewDetailReferenceDocument
Parameter	:	exec [usp_Get_InterviewDetailReferenceDocument] 23
*/
	@InterviewDetailID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@InterviewDetailID <> 0)			
			BEGIN
				SELECT 
					InterviewID,
					RefDocumentFile,
					RefDocumentName,
					RefDocumentType
				FROM [dbo].InterviewDetail IRD
				WHERE ird.InterviewDetailID = @InterviewDetailID
			END
	SET NOCOUNT OFF	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

