
CREATE PROCEDURE [USP_IU_BulkImportFileProcessing]
-- =============================================
--		Author : Sunil Jadhav
-- Create date : 24-04-2023
-- Description : Insert/update Candidate ResumeInfo for AI team 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
--1)      Sunil Jadhav        17 Aug 2023           S3Bucket updatesfor TA             Added @BucketID 
--2       Sunil Jadhav        11 April 2025        Added @CompanyID 
-- =============================================
--DECLARE
@FilePath  NVARCHAR (4000)        =NULL,
@FileStatus  VARCHAR(50)          =NULL,
@BucketFileID NVARCHAR (4000)     =NULL,
@UploadStatus  VARCHAR(250)       =NULL,
@CompanyID   INT                  =0
AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
                          -- Splitting FilePath values and assigning row numbers
                          ;WITH FilePathCTE AS (
                              SELECT value, ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum
                              FROM dbo.String_Split(@FilePath, ',')
                          ),
                          -- Splitting BucketID values and assigning row numbers
                          BucketIDCTE AS (
                              SELECT value, ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNum
                              FROM dbo.String_Split(@BucketFileID, ',')
                          )
                          -- Joining and inserting into BulkImportFileProcessing
                          INSERT INTO BulkImportFileProcessing ( FilePath,FileStatus ,DateTime , BucketFileID,CandidateID,
						         [Message],UploadStatus,CompanyID)
                          SELECT 
						      Fp.Value as filePAth,      
                              @FileStatus AS FileStatus,
                              GETDATE() AS [DateTime] ,
                              bi.value AS BucketFileID,
							  0 AS CandidateID ,
							  NULL AS Message,
							  @UploadStatus,
							  @CompanyID
                          FROM FilePathCTE fp
                          JOIN BucketIDCTE bi ON fp.RowNum = bi.RowNum
                             
        SELECT ProcessingFileID FROM BulkImportFileProcessing WITH(NOLOCK) WHERE FilePath in (SELECT * FROM dbo.String_Split (@FilePath,','))
		                AND DateTime  =(SELECT MAX ( DateTime ) FROM BulkImportFileProcessing WITH (NOLOCK))
		
		SET NOCOUNT OFF
	 END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

