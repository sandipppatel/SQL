CREATE PROCEDURE [usp_Get_InterviewReferenceDocument] 
/*
Author		:	Nehal
Created ON.	:	01/19/2015
Description :	Get usp_Get_InterviewReferenceDocument data 
Parameter	:	exec [usp_Get_InterviewReferenceDocument] 15
*/
	@RefDocumentID INT = 0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON

		IF(@RefDocumentID <> 0)			
			BEGIN
				SELECT 
					RefDocumentID,
					InterviewID,
					RefDocumentFile,
					RefDocumentName,
					RefDocumentType
				FROM [dbo].InterviewReferenceDocument IRD
				WHERE RefDocumentID = @RefDocumentID
			END
	SET NOCOUNT OFF	
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

