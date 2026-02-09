CREATE PROCEDURE [USP_Get_SOCCodeRequirements]
-- =============================================
-- Author : Sandip Patel
-- Create date : 03-02-2025
-- Description : Get Requirements by filtering SOC ocde.
-- Parameters desc: 
--@OnetSOCCodeList -- comma seperated value passing.
--==============================================
--DECLARE
@OnetSOCCodeList	VARCHAR(500) = null
AS
BEGIN
	BEGIN TRY

		SET NOCOUNT ON;
			    
			SELECT ROD.RequirementId, ROD.OnetSOCCodeMasterId, SOC.OnetSOCCode FROM [dbo].[ONetRequirementTxn] ROD WITH(NOLOCK)
				INNER JOIN (Select O.[OnetSOCCode], O.[OnetSOCCodeMasterId] from dbo.split(@OnetSOCCodeList,',') A
				LEFT JOIN [dbo].[OnetSOCCodeMaster] O WITH(NOLOCK) ON A.Data = O.[OnetSOCCode]
				) SOC ON SOC.[OnetSOCCodeMasterId] = ROD.[OnetSOCCodeMasterId]
										 
		SET NOCOUNT OFF;				 
	END TRY
	  BEGIN CATCH
		EXEC dbo.uspErrorHandling
	  END CATCH;
END

GO

