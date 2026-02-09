

CREATE PROCEDURE [Beta_usp_IU_HumanRaceMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update HumanRaceMaster for individual 
/*	
   Parameters	: Exec [Usp_IU_HumanRaceMaster]
					 @HumanRaceID=1
					 ,@HumanRaceText=N'Asian'
*/
-- =============================================
@HumanRaceID INT = 0
,@HumanRaceText VARCHAR(100) = NULL
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@HumanRaceText <> ''
				AND @HumanRaceText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM HumanRaceMaster WITH (NOLOCK)
						WHERE HumanRaceID = @HumanRaceID
						)
					)
			BEGIN
				INSERT INTO [dbo].HumanRaceMaster (HumanRaceText,CompanyID )
				VALUES (@HumanRaceText,@CompanyID )

				SET @ID = IDENT_CURRENT('HumanRaceMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].HumanRaceMaster
					SET HumanRaceText = @HumanRaceText				
						,CompanyID=@CompanyID
				WHERE HumanRaceID = @HumanRaceID

				SET @ID = @HumanRaceID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

