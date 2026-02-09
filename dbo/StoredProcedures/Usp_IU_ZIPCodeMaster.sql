
CREATE PROCEDURE [Usp_IU_ZIPCodeMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Insert or update ZIPCodeMaster for individual 
	-- Parameters	: Exec [Usp_IU_ZIPCodeMaster] 
	-- =============================================
	@ZIPCodeID INT = 0
	,@ZIPCode VARCHAR(15) = NULL
	,@CityID INT = 0
	,@Latitude NUMERIC(9, 6) = NULL
	,@Longitude NUMERIC(9, 6) = NULL
	,@Timezone INT = NULL
	,@DaylightSaving INT = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		SELECT @ZIPCodeID = @ZIPCodeID FROM ZIPCodeMaster  WHERE ZIPCode = RTRIM(LTRIM(@ZIPCode))

		IF (
				@ZIPCode <> ''
				AND @ZIPCode IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM CityMaster WITH (NOLOCK)
						WHERE CityID = @CityID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM ZIPCodeMaster WITH (NOLOCK)
						WHERE ZIPCodeID = @ZIPCodeID
						)
					)
			BEGIN
				INSERT INTO [dbo].ZIPCodeMaster (
					ZIPCode
					,CityID
					,Latitude
					,Longitude
					,Timezone
					,DaylightSaving
					)
				VALUES (
					@ZIPCode
					,@CityID
					,@Latitude
					,@Longitude
					,@Timezone
					,@DaylightSaving
					)

				SET @ID = IDENT_CURRENT('ZIPCodeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].ZIPCodeMaster
				SET ZIPCode = @ZIPCode
					,CityID = @CityID
					,Latitude = @Latitude
					,Longitude = @Longitude
					,Timezone = @Timezone
					,DaylightSaving = @DaylightSaving
				WHERE ZIPCodeID = @ZIPCodeID

				SET @ID = @ZIPCodeID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

