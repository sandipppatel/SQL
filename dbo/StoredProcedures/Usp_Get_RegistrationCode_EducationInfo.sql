CREATE PROCEDURE [Usp_Get_RegistrationCode_EducationInfo]
	-- =============================================
	-- Author		:SHAILESH DESAI
	-- Create date	: 28/01/2019
	-- Description	: Get EducationInfo using RegistrationCode 
	-- Parameters	: Exec [Usp_Get_RegistrationCode_EducationInfo]
	-- MODIFIED BY	: HARESH KYADA
	-- =============================================
		
	@RegistrationCode VARCHAR(50) = NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		SELECT [InstitutionName],
				[Address1] AS InsAddress1,
				[ZIPCodeID] AS InsZIPCodeID
		FROM SchoolRegistrationCode WITH(NOLOCK)
		WHERE RegistrationCode = @RegistrationCode
		
		
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

