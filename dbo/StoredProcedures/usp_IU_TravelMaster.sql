CREATE PROCEDURE [usp_IU_TravelMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Insert or update TravelMaster for individual 
	/*Parameters	: Exec [Usp_IU_TravelMaster] 1,N'0 % - No Travel'
*/
	-- =============================================
	@TravelID INT = 0
	,@WillingToTravelText VARCHAR(200) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@WillingToTravelText <> ''
				AND @WillingToTravelText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM TravelMaster WITH (NOLOCK)
						WHERE TravelID = @TravelID
						)
					)
			BEGIN
				INSERT INTO [dbo].TravelMaster (WillingToTravelText)
				VALUES (@WillingToTravelText)

				SET @ID = IDENT_CURRENT('TravelMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].TravelMaster
				SET WillingToTravelText = @WillingToTravelText
				WHERE TravelID = @TravelID

				SET @ID = @TravelID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

