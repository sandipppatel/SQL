
CREATE PROCEDURE [Usp_AI_GetAll_ARTIEWeights]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/16/2023
-- Description: Get ARTIE Weights
-- Parameters: Exec [Usp_AI_GetAll_ARTIEWeights] 
-- =============================================
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
          SELECT [ARTIEWeightName], [ARTIEWeight] FROM ARTIEWeights WITH (NOLOCK)
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

