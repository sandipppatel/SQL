

CREATE PROCEDURE [Usp_AI_GetAll_ARTIEExperienceWeights]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/16/2023
-- Description: Get ARTIE ExperienceWeights
-- Parameters: Exec [Usp_AI_GetAll_ARTIEExperienceWeights]
-- =============================================
AS

BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
          SELECT [ARTIEExperienceName], [ARTIEExperienceWeight] FROM ARTIEExperienceWeights WITH (NOLOCK)
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

