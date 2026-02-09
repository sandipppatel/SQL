
CREATE PROCEDURE [Usp_SC_GetAll_Comm_DepartmentMaster] 
-- =============================================
-- Author:		Aravindhan
-- Create date:	13-DEC-2023
-- Description:	Get All Department record
-- Parameters: Exec Usp_SC_GetAll_Comm_DepartmentMaster 1



-- =============================================
@CommunityClientID INT=0
AS
     BEGIN         
         SET NOCOUNT ON;
         BEGIN TRY
             SELECT  DISTINCT CDM.CommunityDepartmentID,
                     CommunityDepartmentName    					               
				FROM CommunityDepartmentMaster CDM WITH (NOLOCK)
                  INNER JOIN  CommunityDepartmentTxn CDT WITH (NOLOCK) 
					ON CDM.CommunityDepartmentID = CDT.CommunityDepartmentID                
				  WHERE CDT.CommunityClientID = @CommunityClientID
		     ORDER BY CommunityDepartmentName ASC;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
	    SET NOCOUNT OFF;
     END;

GO

