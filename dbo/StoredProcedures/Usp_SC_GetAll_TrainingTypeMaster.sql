
CREATE PROCEDURE[Usp_SC_GetAll_TrainingTypeMaster]
-- =============================================
-- Author:		Aravindhan 
-- Create date:  30 Mar 2022
-- Description:	Get all TrainingTypeMaster data which are active  
-- EXEC [Usp_SC_GetAll_TrainingTypeMaster] 
-- =============================================
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	BEGIN TRY		                  
					 SELECT TrainingTypeMasterID,
							TrainingType,							
							IsActive,
							CompanyID 
					 FROM TrainingTypeMaster WITH(NOLOCK)
					 WHERE 
						IsActive = 1 
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH

	SET NOCOUNT OFF;
END

GO

