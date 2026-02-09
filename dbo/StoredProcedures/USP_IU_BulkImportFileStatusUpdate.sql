CREATE PROCEDURE [USP_IU_BulkImportFileStatusUpdate]
---- =============================================
----		Author : Sunil Jadhav
---- Create date : 24-04-2023
---- Description : Insert/update BulkImportFileStatusUpdate for AI team 
----==============================================
----Change History
----Sr,No         Name               Date              CAB ID/Reason                       Changes 
--1)      Anugrah Shrivastava       13 Dec 2023     S3Bucket updatesfor SP       Added CandidateID ,Message
---- =============================================
--DECLARE
@ProcessingFileID INT    =0,   
@FileStatus VARCHAR (50) =NULL,
@CandidateID INT         =0,
@Message  NVARCHAR (2000)=NULL,
@UploadStatus VARCHAR(250) = NULL
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		


		UPDATE BulkImportFileProcessing
		   SET FileStatus = @FileStatus,
		      CandidateID = @CandidateID,
			  [Message]   =  @Message,
			  UploadStatus = @UploadStatus   
		WHERE ProcessingFileID=@ProcessingFileID

		SET NOCOUNT OFF;
	 END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

