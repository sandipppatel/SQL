CREATE PROCEDURE [usp_IU_VisaMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 22-01-2016
	-- Description	: Insert or update VisaMaster for individual 
	/*Parameters	: Exec [Usp_IU_VisaMaster] 1,N'L1'
*/
	-- =============================================
	@VisaID INT = 0
	,@VisaName VARCHAR(100) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@VisaName <> ''
				AND @VisaName IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM VisaMaster WITH (NOLOCK)
						WHERE VisaID = @VisaID
						)
					)
			BEGIN
				INSERT INTO [dbo].VisaMaster (VisaName)
				VALUES (@VisaName)

				SET @ID = IDENT_CURRENT('VisaMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].VisaMaster
				SET VisaName = @VisaName
				WHERE VisaID = @VisaID

				SET @ID = @VisaID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

