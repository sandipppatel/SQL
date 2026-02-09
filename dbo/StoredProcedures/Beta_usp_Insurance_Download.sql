CREATE PROCEDURE [Beta_usp_Insurance_Download] 
/*
Author		:	Shailesh Desai
Created ON.	:	05-03-2019
Description :	For Download Insurance Attachment
Parameter	:	exec Beta_usp_Insurance_Download] 
				@GeneralDocumentsID=1
  
*/	
	@CandidateID INT = 0	
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

			SELECT FileDocument AS FileContent
					,FileType
					,FileExtension
					,FileName										 
			FROM CandidateEnrollementConfirmationDocuments
			WHERE CandidateID = @CandidateID
			
		SET NOCOUNT OFF
	END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

