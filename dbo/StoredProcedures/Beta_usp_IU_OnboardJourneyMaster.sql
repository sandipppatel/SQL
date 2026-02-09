CREATE PROCEDURE [Beta_usp_IU_OnboardJourneyMaster]
	-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2020
-- =============================================
@OnboardJourneyID INT=0
,@JourneyTitle VARCHAR(50)=NULL
,@CompanyID INT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@JourneyTitle <> ''
				AND @JourneyTitle IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM OnboardJourneyMaster WITH (NOLOCK)
						WHERE OnboardJourneyID = @OnboardJourneyID
						)
					)
				BEGIN
					INSERT INTO [dbo].OnboardJourneyMaster (
						JourneyTitle
						,CompanyID 
						)
					VALUES (
						@JourneyTitle						
						,@CompanyID 
						)

					SET @ID = IDENT_CURRENT('OnboardJourneyMaster')
				END
			ELSE
				BEGIN
					UPDATE [dbo].OnboardJourneyMaster
					SET JourneyTitle = @JourneyTitle												
					WHERE OnboardJourneyID = @OnboardJourneyID
					AND CompanyID=@CompanyID
					SET @ID = @OnboardJourneyID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

