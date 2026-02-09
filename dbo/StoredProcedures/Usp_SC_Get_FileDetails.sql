
CREATE PROCEDURE [Usp_SC_Get_FileDetails]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	26 May 2022
-- Description:	Get file details
-- EXEC Usp_SC_Get_FileDetails 3764
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY	
		     select 
				  RD.FileName as VFileName,
				  RD.FileType as VFileType,
				  RD.FileExtension as VFileExtension,
				  FileDocument,
				  RCU.FileType,
				  RCU.FileExtension, 
				  RCU.FileName
		    from RequirementDocument RD with (NoLock) 
			    inner join RequirementMaster R with (NoLock) 
			On RD.RequirementID = R.RequirementID
			     inner join RequirementUpdateClient  RCU with (NoLock) 
			On RCU.RequirementID = R.RequirementID
                WHERE R.RequirementID= @RequirementID  and 	RD.FileType != ''
		 							 			             
            END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

