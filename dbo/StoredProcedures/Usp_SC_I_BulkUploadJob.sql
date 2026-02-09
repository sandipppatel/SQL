

CREATE PROCEDURE[Usp_SC_I_BulkUploadJob]
 --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- =============================================
-- Author:		Aravindhan. R
-- Create date:- 27-01-2022
-- Description:	Inserting  Upload Job Data
-- =============================================

@ClientID INT=0
,@dtTable TT_SC_JobUploadInsertType  READONLY
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
		DECLARE @ClientName VARCHAR(255),@JobScrapingCompanyID INT=0
		SELECT @ClientName=ClientName from ClientMaster WITH(NOLOCK) WHERE ClientID=@ClientID
		
		 
		IF EXISTS(SELECT 1 FROM ClientMaptoScrapingCompany WITH(NOLOCK) WHERE ClientID=@ClientID)
			BEGIN				
				SELECT @JobScrapingCompanyID=JobScrapingCompanyID FROM ClientMaptoScrapingCompany WITH(NOLOCK) WHERE ClientID=@ClientID 

				IF NOT EXISTS( SELECT 1 FROM ClientMaptoScrapingCompany WITH(NOLOCK) WHERE ClientID=@ClientID)
					BEGIN					
						INSERT INTO ClientMaptoScrapingCompany(ClientID,JobScrapingCompanyID)
						VALUES(@ClientID,@JobScrapingCompanyID)
					END
			END
		ELSE
			BEGIN
				
				IF NOT EXISTS(SELECT 1 FROM JobScrapingCompany WITH(NOLOCK) WHERE Company=@ClientName)
					BEGIN
						INSERT INTO JobScrapingCompany(Company,FileName,AuthToken,URL,FilePath,FileSize,DateUpdated,IsActive)
						VALUES(@ClientName,'Manual',NULL,NULL,NULL,NULL,GETDATE(),1)

						SET @JobScrapingCompanyID = IDENT_CURRENT('JobScrapingCompany')

						INSERT INTO ClientMaptoScrapingCompany(ClientID,JobScrapingCompanyID)
						VALUES(@ClientID,@JobScrapingCompanyID)
					END
				ELSE
					BEGIN
						SELECT @JobScrapingCompanyID = JobScrapingCompanyID FROM JobScrapingCompany WITH(NOLOCK) WHERE Company=@ClientName

						INSERT INTO ClientMaptoScrapingCompany(ClientID,JobScrapingCompanyID)
							VALUES(@ClientID,@JobScrapingCompanyID)
					END
			END


		DECLARE  @min INT = 1  
		DECLARE @max INT
		SELECT @max = COUNT(0) FROM @dtTable 

		While (@min<=@max)
			BEGIN
				DECLARE @ID INT
				
				INSERT INTO [dbo].[JobCollection](   								
					[JobTitle],	
					[Location],
					[ZipCode],
					[JobDescription],
					[IsActive],	
					[CreatedDate],
					[JobScrapingCompanyID],
					[Client],
					[Source]
				)
				SELECT 
					[JobTitle],	
					[Location],
					[ZipCode],
					[JobDescription],
					1,		
					GETDATE(),
					@JobScrapingCompanyID,
					@ClientName,
					'Upload'
					 
				FROM @dtTable WHERE   ID = @min
				
				SET @ID = IDENT_CURRENT('JobCollection')	

			   INSERT INTO [dbo].[JobCollectionExtension](
					JobCollectionID,
					Qualification,
					Experience,
					JobType,
					UploadType
				)
			   SELECT 
					@ID,
					Qualification,
					Experience,
					JobType,
					1 -- upload csv type
				FROM @dtTable WHERE ID = @min

				SET @min=@min+1		
			END
		COMMIT TRANSACTION;
	
		SELECT 1;
	END TRY
	BEGIN CATCH
			IF @@TRANCOUNT > 0
				ROLLBACK TRANSACTION;
			EXEC uspErrorHandling;
		SELECT 0;
	END CATCH;
SET NOCOUNT OFF;
END

GO

