


CREATE PROCEDURE [Beta_usp_IU_VisaMasterByCountry]
	-- =============================================
	-- Author		: Kruti tur
	-- Create date	: 02-03-2023
	-- Description	: Insert or update VisaMaster for individual 
	/*Parameters	: Exec [Beta_usp_IU_VisaMasterByCountry] 1,N'L1'
*/
	-- =============================================
	@VisaID INT = 0
	,@VisaName VARCHAR(100) = NULL
	,@CompanyID TINYINT = NULL
	,@CountryID INT = NULL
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
				IF((select count(*) from VisaMaster where VisaName = @VisaName and CompanyID = @CompanyID and CountryID = @CountryID )= 0)
				BEGIN
					INSERT INTO [dbo].VisaMaster (VisaName,CompanyID,CountryID)
					VALUES (@VisaName,@CompanyID,@CountryID)

					SET @ID = IDENT_CURRENT('VisaMaster')
				END
				ELSE
				BEGIN
				set @ID = 0
				END
				END
			ELSE
				BEGIN
				if((select count(*) from VisaMaster where VisaName = @VisaName and CompanyID = @CompanyID and CountryID = @CountryID and VisaID not in (@VisaID))= 0)
				begin
				UPDATE [dbo].VisaMaster
						SET VisaName = @VisaName
							
					WHERE VisaID = @VisaID

					SET @ID = @VisaID 
				end 
				else 
				begin
				set @ID = 0
				end 
					
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

