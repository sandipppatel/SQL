CREATE PROCEDURE [usp_Get_HiringStatusMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 19-01-2016
-- Description	: Get Single Record of dbo.HiringStatusMaster
-- Parameters	: Exec [usp_Get_HiringStatusMaster] @HiringStatusID=1
						/*Parameters will pass soon*/
-- =============================================
 -- Parameters for HiringStatusMaster Table
 @HiringStatusID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				HiringStatusID, 
  				HiringStatusText
  		FROM dbo.HiringStatusMaster WITH(NOLOCK)
  		WHERE HiringStatusID= @HiringStatusID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

