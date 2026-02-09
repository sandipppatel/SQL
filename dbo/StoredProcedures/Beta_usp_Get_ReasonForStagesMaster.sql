


CREATE PROCEDURE [Beta_usp_Get_ReasonForStagesMaster]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 16-08-2019
	-- Description	: Get Single Record of dbo.ReasonForStagesMaster
	-- Parameters	: Exec [Beta_usp_Get_ReasonForStagesMaster] 
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for ReasonForStagesMaster Table
	@CompanyID tinyint=1
	,@ReasonID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				RSM.ReasonID
				,RSM.ReasonText
				,RSM.ActionID
				,RSM.CompanyID
				,AM.ActionName
  		FROM dbo.ReasonForStagesMaster RSM WITH(NOLOCK)
			LEFT JOIN ActionMaster AM WITH(NOLOCK)
				ON AM.ActionID=RSM.ActionID
  		WHERE RSM.CompanyID=@CompanyID
			AND	 RSM.ReasonID= @ReasonID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

