
CREATE PROCEDURE [Beta_Usp_Get_ProbabilityImpactMapping]
	-- =============================================
	-- Author: Sweta Rana
	-- Create date	:16-12-2019
	-- Description	: Probability Impact mapping for Risk value
	-- Parameters	: Exec [Beta_Usp_Get_ProbabilityImpactMapping] 1,2
	-- =============================================
	@ProbabilityID INT = 0,
	@ImpactID INT = 0,
	@CompanyID TINYINT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF @ImpactID > 0 AND @ProbabilityID > 0
		  BEGIN
			 	SELECT 
				--PIM.ProbabilityImpactMappingID,
				ISNULL(PIM.RiskValue,0)
				FROM ProbabilityImpactMapping PIM WITH (NOLOCK) 
			WHERE  PIM.ProbabilityID = @ProbabilityID 
				AND PIM.ImpactID = @ImpactID
				AND CompanyID=@CompanyID
		  END
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

