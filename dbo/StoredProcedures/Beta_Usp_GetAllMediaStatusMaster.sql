CREATE PROCEDURE [Beta_Usp_GetAllMediaStatusMaster]
-- =============================================
-- Author:		Apeksha Patel
-- Create date:	29-July-2019
-- Description:	get all media status master
-- EXEC Beta_Usp_GetAllMediaStatusMaster 
-- =============================================
-- Add the parameters for the stored procedure here	

AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
        
         -- Insert statements for procedure here
         BEGIN TRY
             SELECT MSM.MediaStatusID,
                    MSM.MediaStatus,
                    COUNT(0) OVER() AS TotalCount
             FROM MediaStatusMaster MSM WITH (NOLOCK)
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

