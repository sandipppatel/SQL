CREATE PROCEDURE [Beta_usp_IU_NewVisa]
	-- =============================================
	-- Author :	Shailesh Desai
	-- Create date	: 20/Feb/2023
	-- Description	: Insert or update Visa for individual 
	/*Parameters	: Exec [Beta_usp_IU_NewVisa] 1,N'L1'
*/
	-- =============================================
	@VisaID INT = 0
	,@VisaName VARCHAR(100) = NULL
	,@CompanyID TINYINT = NULL
	,@CountryID INT = NULL
	,@CreatedBy INT = NULL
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
						WHERE VisaName = @VisaName AND CountryID = @CountryID
						)
					)
				BEGIN
					INSERT INTO [dbo].VisaMaster (VisaName,CompanyID,CountryID,CreatedBy)
					VALUES (@VisaName,@CompanyID,@CountryID,@CreatedBy)

					SET @ID = IDENT_CURRENT('VisaMaster')
				END
			ELSE
				BEGIN
					SET @ID = (SELECT VisaID FROM VisaMaster WITH (NOLOCK) WHERE VisaName = @VisaName AND CountryID = @CountryID)
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

