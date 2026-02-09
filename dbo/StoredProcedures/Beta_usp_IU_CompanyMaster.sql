

CREATE PROCEDURE [Beta_usp_IU_CompanyMaster]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 09/12/2017
	-- Description	: Insert or update CompanyMaster for individual 
	/*
		Parameters	: Exec [Usp_IU_CompanyMaster]			
					  @CompanyID =1
					  ,@CompanyCode=N'RCI00001'
					  ,@CompanyName=N'Rangam Consultants Inc.' 
					  ,@IsActive=1
					  ,@CompanyBusinessTypeTxns=N'3'
					  ,@CompanyWebsiteText =N'www.rangam.COM'
					  ,@CompanyMarketingSignatureText  = N'
		*/
	-- =============================================
	@CompanyID INT=0
	,@CompanyCode VARCHAR(20) = NULL
	,@CompanyName VARCHAR(100)= NULL
	,@IsActive BIT = 0
	,@CompanyWebsiteText VARCHAR(255) = NULL	
	,@CompanyLogoImage VARBINARY(MAX) = NULL
	,@CompanyLogoName VARCHAR(300) = NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@CompanyName IS NOT NULL AND @CompanyName<>'')
		BEGIN
			IF (@CompanyID=0 
				OR NOT EXISTS (SELECT 1 FROM CompanyMaster WITH (NOLOCK) WHERE CompanyID = @CompanyID))				
				BEGIN
					INSERT INTO [dbo].CompanyMaster (CompanyCode,CompanyName,IsActive)
						VALUES (RTRIM(LTRIM(@CompanyCode)),RTRIM(LTRIM(@CompanyName)),@IsActive)
		
					SET @CompanyID=IDENT_CURRENT('CompanyMaster')					
				END
			ELSE
				BEGIN
					UPDATE [dbo].CompanyMaster
						SET CompanyCode = RTRIM(LTRIM(@CompanyCode))
							,CompanyName =RTRIM(LTRIM( @CompanyName))
							,IsActive = @IsActive
					WHERE CompanyID = @CompanyID
					SET @CompanyID = @CompanyID
				END

			--INSERT/UPDATE FOR TXNS TABLES
			IF(@CompanyID<>0)
				BEGIN
					IF(@CompanyWebsiteText<>'' AND @CompanyWebsiteText IS NOT NULL)
						BEGIN
							IF NOT EXISTS (SELECT 1 FROM CompanyWebsite WITH (NOLOCK) WHERE CompanyID = @CompanyID)				
								BEGIN
									INSERT INTO [dbo].CompanyWebsite (CompanyWebsiteText,CompanyID)
									VALUES (RTRIM(LTRIM(@CompanyWebsiteText)),@CompanyID)
								END
							ELSE
								BEGIN
									UPDATE [dbo].CompanyWebsite
										SET CompanyWebsiteText = RTRIM(LTRIM(@CompanyWebsiteText))
									WHERE CompanyID = @CompanyID
								END
						END

					IF(@CompanyLogoImage<>'' AND @CompanyLogoImage IS NOT NULL AND @CompanyLogoName<>'' AND @CompanyLogoName IS NOT NULL)
						BEGIN
							IF NOT EXISTS (SELECT 1 FROM CompanyLogo WITH (NOLOCK) WHERE CompanyID = @CompanyID)				
								BEGIN
									INSERT INTO [dbo].CompanyLogo(CompanyLogoImage,CompanyLogoName,CompanyID)
										VALUES (@CompanyLogoImage,RTRIM(LTRIM(@CompanyLogoName)),@CompanyID)
								END
							ELSE
								BEGIN
									UPDATE [dbo].CompanyLogo
										SET CompanyLogoImage = @CompanyLogoImage
											,CompanyLogoName=RTRIM(LTRIM(@CompanyLogoName))
									WHERE CompanyID = @CompanyID
								END
						END
				END
		END

		

		SELECT @CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

