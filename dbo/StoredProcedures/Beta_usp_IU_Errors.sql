CREATE PROCEDURE [Beta_usp_IU_Errors]
	-- =============================================
	-- Author: HARESH KYADA
	-- Create date	: 30-AUG-2018
	-- Description	: Insert or update Errors for individual 
	/*Parameters	: Exec [Usp_IU_Errors] 
*/
	-- =============================================
	@ErrorMessage VARCHAR(MAX) = NULL
	,@ErrorDescription VARCHAR(MAX) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		INSERT INTO [dbo].Errors (
					ErrorDateTime
					,ErrorMessage
					,ErrorDescription
					)
				VALUES (
					GETDATE()
					,RTRIM(LTRIM(@ErrorMessage))
					,RTRIM(LTRIM(@ErrorDescription))
					)

				SET @ID = IDENT_CURRENT('Errors')
			

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

