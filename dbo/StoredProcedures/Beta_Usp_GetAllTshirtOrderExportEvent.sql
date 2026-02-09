CREATE PROCEDURE [Beta_Usp_GetAllTshirtOrderExportEvent]
-- =============================================
-- Author:		Bhavesh Rabari
-- Create date:	24-Nov-2020
-- Description:	get Event name from Media, for tshirt order export functionality.
-- EXEC Beta_Usp_GetAllTshirtOrderExportEvent 
-- =============================================
-- Add the parameters for the stored procedure here	

AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
        
         -- Insert statements for procedure here
         BEGIN TRY
             SELECT DISTINCT TOM.MedimasterID as MediaMasterID,
                    MM.Title
             FROM SiaCwsTshirtOrderMaster TOM WITH (NOLOCK)
			 INNER JOIN MediaMaster MM ON MM.MediaMasterID= TOM.MedimasterID ORDER BY Title ASC
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

