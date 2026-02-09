CREATE PROCEDURE [Beta_Usp_GetAllMediaTypeMaster]
-- =============================================
-- Author:		Apeksha Patel
-- Create date:	29-July-2019
-- Description:	get all media type master
-- EXEC Beta_Usp_GetAllMediaTypeMaster 
-- =============================================
-- Add the parameters for the stored procedure here	

AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
        
         -- Insert statements for procedure here
         BEGIN TRY
             SELECT MTM.MediaTypeMasterID,
                    MTM.MediaType,
                    COUNT(0) OVER() AS TotalCount
             FROM [MediaTypeMaster] MTM WITH (NOLOCK)
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

