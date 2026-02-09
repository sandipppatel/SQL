
CREATE PROCEDURE [Usp_IU_Replica_FeedbackFileTxn]
-- =============================================
-- Author: Sandip Patel
-- Create date	: 21-Aug-2018
-- Description	: Insert or update Replica_FeedbackFile for individual 
-- Parameters	: Exec [Usp_IU_Replica_FeedbackFileTxn] 
-- =============================================
@FeedbackFileTxnID INT            = 0,
@FeedbackID        INT            = 0,
@FileName          VARCHAR(255)   = '',
@FileType          VARCHAR(255)   = '',
@FileExtension     VARCHAR(255)   = '',
@FileContent       VARBINARY(MAX) = NULL
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @ID INT;
             IF(@FileName IS NOT NULL
                OR @FileName <> '')
                 BEGIN
                     IF(@FeedbackID IS NOT NULL)
                         BEGIN
                             INSERT INTO Replica_FeedbackFileTxn
                             (FeedbackID,
                              FileName,
                              FileType,
                              FileExtension,
                              FileContent,
						[FileUploadedDate]
                             )
                             VALUES
                             (@FeedbackID,
                              isnull(@FileName, '-'),
                              isnull(@FileType, '-'),
                              isnull(@FileExtension, '-'),
                              @FileContent,
						GETDATE()
                             );
                         END;
                 END;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

