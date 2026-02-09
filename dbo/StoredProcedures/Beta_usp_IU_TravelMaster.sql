

CREATE PROCEDURE [Beta_usp_IU_TravelMaster]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
	-- Description	: Insert or update TravelMaster for individual 
	/*Parameters	: Exec [Usp_IU_TravelMaster] 1,N'0 % - No Travel'
*/
	-- =============================================
	@TravelID INT = 0
	,@WillingToTravelText VARCHAR(200) = NULL
	,@CompanyID TINYINT=NULL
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
					INSERT INTO [dbo].TravelMaster (WillingToTravelText,CompanyID)
					VALUES (@WillingToTravelText,@CompanyID)

					SET @ID = IDENT_CURRENT('TravelMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].TravelMaster
						SET WillingToTravelText = @WillingToTravelText
							,CompanyID=@CompanyID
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

