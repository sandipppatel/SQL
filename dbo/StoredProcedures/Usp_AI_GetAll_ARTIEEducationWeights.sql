
CREATE PROCEDURE [Usp_AI_GetAll_ARTIEEducationWeights]
-- =============================================
-- Author: Jeevanshu Dua
-- Create date: 2/16/2023
-- Description: Get ARTIE ARTIE EducationWeights
-- Parameters: Exec [Usp_AI_GetAll_ARTIEEducationWeights]
-- =============================================
AS
BEGIN
      BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
          SELECT [ARTIEEducationWeightName], [ARTIEEducationWeight] FROM ARTIEEducationWeights WITH (NOLOCK)
    END TRY
      BEGIN CATCH
        EXEC dbo.uspErrorHandling
      END CATCH;
END

GO

