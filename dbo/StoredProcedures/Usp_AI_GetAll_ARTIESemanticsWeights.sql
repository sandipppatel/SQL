
CREATE PROCEDURE [Usp_AI_GetAll_ARTIESemanticsWeights]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/16/2023
-- Description: Get ARTIE Semantic Weights
-- Parameters: Exec [Usp_AI_GetAll_ARTIESemanticsWeights]
-- =============================================
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
          SELECT [ARTIESemanticsWeightName], [ARTIESemanticsWeight] FROM ARTIESemanticsWeights WITH (NOLOCK)
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

