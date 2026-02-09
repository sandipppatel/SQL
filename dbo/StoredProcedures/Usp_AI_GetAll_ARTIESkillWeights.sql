
CREATE PROCEDURE [Usp_AI_GetAll_ARTIESkillWeights]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/16/2023
-- Description: Get ARTIE SkillWeights
-- Parameters: Exec [Usp_AI_GetAll_ARTIESkillWeights]
-- =============================================
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
          SELECT ARTIESkillWeightName, ARTIESkillWeight FROM ARTIESkillWeights WITH (NOLOCK)
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

