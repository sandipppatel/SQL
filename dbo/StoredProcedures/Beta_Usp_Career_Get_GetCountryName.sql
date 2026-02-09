CREATE PROCEDURE [Beta_Usp_Career_Get_GetCountryName]
-- =============================================
--		Author : Srishti Gaur
-- Create date : 06-11-2023
-- Description : Beta_Usp_Career_Get_GetCountryName 
-- added RequirementID as bug reported
--==============================================
	@RequirementID INT
AS
BEGIN
	BEGIN TRY
    SET NOCOUNT ON
    BEGIN
		SELECT CM.CountryName FROM CountryMaster CM WITH(NOLOCK)
		JOIN Requirementmaster RM WITH(NOLOCK) ON RM.CountryId = CM.CountryId Where RM.RequirementID = @RequirementID;
    END
	SET NOCOUNT OFF
	END TRY

  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END;

GO

