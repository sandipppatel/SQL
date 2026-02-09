
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 10-08-2022
-- Description:	Indicator Box _ Post to SA
-- =============================================
CREATE PROCEDURE[Usp_SC_IndicatorBox_PostToSA] @JobCollectionID INT = 0,
@ClientID INT = 0, 
@JobTitle VARCHAR(200) = NULL,
@JobDescription VARCHAR(MAX) = NULL,
@Location VARCHAR(200) = NULL,
@JobZipcode VARCHAR(200) = NULL,
@Source VARCHAR(25) = 'Direct Employer',
@JAI AS DECIMAL(5, 2) = NULL,
@LAI AS DECIMAL(5, 2) = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY

		DECLARE @JobScrapingCompanyID INT = 0;
		DECLARE @ClientName AS VARCHAR(250);

		SET @ClientName = (SELECT TOP 1 ClientName FROM ClientMaster WITH(NOLOCK) WHERE ClientID = @ClientID);

		IF EXISTS (SELECT
					1
				FROM ClientMaptoScrapingCompany WITH (NOLOCK)
				WHERE ClientID = @ClientID)
		BEGIN
			SELECT
				@JobScrapingCompanyID = JobScrapingCompanyID
			FROM ClientMaptoScrapingCompany WITH (NOLOCK)
			WHERE ClientID = @ClientID;			 
		END
		ELSE
		BEGIN
			IF NOT EXISTS (SELECT
						1
					FROM JobScrapingCompany WITH (NOLOCK)
					WHERE Company = @ClientName)
			BEGIN
				INSERT INTO JobScrapingCompany (Company, FileName, AuthToken, URL, FilePath, FileSize, DateUpdated, IsActive)
					VALUES (@ClientName, 'Manual', NULL, NULL, NULL, NULL, GETDATE(), 1);

				SET @JobScrapingCompanyID = IDENT_CURRENT('JobScrapingCompany');

				INSERT INTO ClientMaptoScrapingCompany (ClientID, JobScrapingCompanyID)
					VALUES (@ClientID, @JobScrapingCompanyID);
			END
			ELSE
			BEGIN
				SELECT
					@JobScrapingCompanyID = JobScrapingCompanyID
				FROM JobScrapingCompany WITH (NOLOCK)
				WHERE Company = @ClientName;
				IF NOT EXISTS (SELECT
							1
						FROM ClientMaptoScrapingCompany WITH (NOLOCK)
						WHERE JobScrapingCompanyID = @JobScrapingCompanyID)
				BEGIN
					INSERT INTO ClientMaptoScrapingCompany (ClientID, JobScrapingCompanyID)
						VALUES (@ClientID, @JobScrapingCompanyID);
				END;
			END
		END

		INSERT INTO [dbo].[JobCollection] ([Client],
		[JobTitle],
		[Source],
		[JobDescription],
		[Location],
		[ZipCode],
		[IsActive],
		[CreatedDate],
		[JobScrapingCompanyID])
			VALUES (RTRIM(LTRIM(@ClientName)), RTRIM(LTRIM(@JobTitle)), @Source, RTRIM(LTRIM(@JobDescription)), RTRIM(LTRIM(@Location)), @JobZipcode, 1, GETDATE(), @JobScrapingCompanyID);

		SET @JobCollectionID = IDENT_CURRENT('JobCollection');

					INSERT INTO [dbo].[JobCollectionScore]
				([JobCollectionID]
				,[PAI]
				,[LAI]
				,[ScoreDate])
			VALUES
				(@JobCollectionID
				,@JAI
				,@LAI
				,GETDATE());

		SELECT @JobCollectionID;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

SELECT * FROM JobCollection ORDER BY 1 DESC

GO

