
CREATE PROCEDURE [Usp_AI_GetAll_ARTIEPriorityWeights]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/16/2023
-- Description: Get ARTIE PriorityWeights
-- Parameters: Exec [Usp_AI_GetAll_ARTIEPriorityWeights]
-- =============================================
AS
BEGIN
      BEGIN TRY
        SELECT [ARTIEPriorityWeightName], [ARTIEPriorityWeight] FROM ARTIEPriorityWeights WITH (NOLOCK)
      END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

