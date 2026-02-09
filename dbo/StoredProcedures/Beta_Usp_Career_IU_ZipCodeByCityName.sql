CREATE PROCEDURE  [Beta_Usp_Career_IU_ZipCodeByCityName]
-- =============================================
-- Author:		Shailesh DesaiRaval
-- Create date: 14 Sept 2022
-- Description:	Insert Candidate ZipCode if not exists
--   EXEC  [dbo].[Beta_Usp_Career_IU_ZipCodeByCityName] 'SN2 8AA','Swindon',6, 'Gorse Hill and Pinehurst'
-- =============================================
	-- Add the parameters for the stored procedure here
	@ZipCode NVARCHAR(8) = NULL,
	@CityName VARCHAR(150) = NULL,
	@CountryID INT = 0,
	@StateName VARCHAR(150) = NULL,
	@Ward VARCHAR(150) = NULL
AS
BEGIN
	DECLARE @ID INT = 0, @CityID INT = 0, @StateID INT = 0, @CompanyID INT = 0
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	IF @Ward = ''
	BEGIN
		SET @Ward = NULL
	END
    -- Insert statements for procedure here
	BEGIN TRY
		IF @CountryID > 0
		BEGIN
			SELECT @CompanyID = CompanyID FROM dbo.CountryMaster WITH (NOLOCK) WHERE CountryID = @CountryID

			IF (@StateName IS NOT NULL AND @StateName <> '') AND NOT EXISTS(SELECT 1 FROM StateMaster WITH(NOLOCK) WHERE StateName = @StateName AND CountryID = @CountryID)
			BEGIN
				DECLARE @initials varchar(250) = substring(@StateName,1,2)
				
				INSERT INTO StateMaster
				(
					StateName,
					StateShortName,
					CountryID,
					CompanyID
				)
				VALUES
				(
					@StateName,
					@initials,
					@CountryID,
					@CompanyID
				)
				SELECT @StateID = IDENT_CURRENT('StateMaster')
			END
			ELSE
			BEGIN
				SELECT @StateID = StateID FROM StateMaster WITH(NOLOCK) WHERE StateName = @StateName AND CountryID = @CountryID
			END

			IF (@CityName IS NOT NULL AND @CityName <> '') AND 
			NOT EXISTS(SELECT 1 FROM CityMaster WITH(NOLOCK) WHERE CityName = @CityName AND StateID = @StateID)
			BEGIN
				INSERT INTO CityMaster
				(
					CityName,
					StateID,
					CompanyID
				)
				VALUES
				(
					@CityName,
					@StateID,
					@CompanyID
				)
				SELECT @CityID = IDENT_CURRENT('CityMaster')
			END
			ELSE
			BEGIN
				SELECT @CityID = CityID FROM CityMaster WITH(NOLOCK) WHERE CityName = @CityName AND StateID = @StateID
			END

			IF @CityID > 0
			BEGIN
				IF NOT EXISTS(SELECT 1 FROM ZipCodeMaster WITH(NOLOCK) WHERE ZipCode = @ZipCode AND CityID = @CityID)
				BEGIN
					INSERT INTO ZipCodeMaster
					(
						ZIPCode
						,CityID,
						CompanyID
						--,Ward
						--,CreatedDate
						--,IsApproved
						--,IsEnteredByCandidate
					)
					VALUES
					(
						@ZipCode,
						@CityID,
						@CompanyID
						--@Ward,
						--GETDATE(),
						--0,
						--1
					)
					SELECT @ID = IDENT_CURRENT('ZipCodeMaster')
				END
				ELSE
				BEGIN
					SELECT @ID = ZIPCodeID FROM ZipCodeMaster WITH(NOLOCK) WHERE ZipCode = @ZipCode AND CityID = @CityID
				END
			END
		END

		SELECT @ID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0
	END CATCH	
	SET NOCOUNT OFF;
END

GO

