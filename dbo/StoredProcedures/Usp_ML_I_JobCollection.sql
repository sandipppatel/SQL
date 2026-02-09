CREATE PROCEDURE [Usp_ML_I_JobCollection]
-- =============================================
-- Author:		Sunil Patel
-- Create date:	10-12-2022
-- Description:	Insert Jobs.
-- execdbo. [Usp_ML_I_JobCollection]  
--@
-- =============================================
@JobCollectionID		int = 0 ,
@JobTitle				NVARCHAR(1000) = N'',
@JobDescription			NVARCHAR(MAX) = N'',
@ZipCode				VARCHAR(200) = '',
@Location				VARCHAR(200) = '',
@JAI					decimal (5,2) = NULL,
@LAI					decimal (5,2) = NULL,
@CreatedBy				int = NULL,
@Client					VARCHAR(200) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		BEGIN TRANSACTION;	
		
		DECLARE @JobScrapingCompanyID INT  =0 
		IF EXISTS(Select  1 from JobScrapingCompany WITH(NOLOCK) WHERE Company = @Client and @Client IS NOT NULL)
		BEGIN
		   Select @JobScrapingCompanyID = JobScrapingCompanyID from JobScrapingCompany WITH(NOLOCK) WHERE Company = @Client 
		END
		ELSE 
		BEGIN
			INSERT INTO  JobScrapingCompany (Company,IsActive,DateUpdated )
			VALUES(@Client, 1, getdate())

			SET @JobScrapingCompanyID  = IDENT_Current('JobScrapingCompany') 
		END 

		INSERT INTO JobCollection(
		Client,JobTitle,Source,Location,ZipCode,JobDescription,IsActive,IsExpired,ExpirationDate,JobScrapingCompanyID,CreatedDate)
			VALUES(	@Client, @JobTitle, 'AI', @Location,  @ZipCode, @JobDescription, 1, 0, DATEADD(day, 10, GETDATE()),@JobScrapingCompanyID, GETDATE()) 

		SET @JobCollectionID = IDENT_Current('JobCollection') 

		IF @JobCollectionID > 0 
		BEGIN
			EXEC Usp_SC_IU_JobCollectionScore @JobCollectionID, @JAI,@LAI,@CreatedBy,@JobScrapingCompanyID,1
		END

		COMMIT TRANSACTION;
		SET NOCOUNT OFF;

		   SELECT @JobCollectionID as JobCollectionID,  @JobScrapingCompanyID as ClientID
	 	  		
	END TRY
	BEGIN CATCH
	SELECT 0;
		EXEC dbo.Usperrorhandling;             
		   SELECT 0 as JobCollectionID,  0 as ClientID
	END CATCH;
END;

GO

