  
  
  
CREATE PROCEDURE [dbo].[Beta_usp_GetAll_RequirementAssignTxn_ByIDs]   
/*  
Author  : Haresh  
Created ON. : 23-10-2017  
Description : Get Requirement by req IDs   
Parameter : exec [usp_Get_RequirementAssignTxn] @RequirementID = NULL 

Srno.		UpdatedBy			UpdatedOn			Comment
1.			Brijesh				20-May-2025			CAB 11566
*/  
@RequirementIDs VARCHAR(500) = NULL  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
  
  DECLARE @tblType TABLE  
        (  
          rowId INT,  
          RequirementID INT  
        )  
  INSERT INTO @tblType  
  SELECT *  
  FROM DelimitedSplit8K(@RequirementIDs, ',')  
  
    
  SELECT RM.RequirementID  
   ,RM.RequirementCode  
   ,JTM.JobTitleText  
   ,CM.ClientName   
   ,RST.UserID  
   ,RST.IsRequirementAssignedActive  
   ,RST.RequirementAssignDate   
   ,RST.IsPrimary     
  FROM RequirementMaster RM WITH(NOLOCK)  
   INNER JOIN JobTitleMaster JTM WITH(NOLOCK)  
    ON jtm.jobtitleId=RM.jobtitleID  
   INNER JOIN ClientMaster CM WITH(NOLOCK)  
    ON CM.ClientID=RM.ClientID  
   INNER JOIN @tblType tb   
    ON tb.RequirementID=RM.RequirementID 
	LEFT JOIN (
    SELECT 
        RST.RequirementID,
        RST.UserID,
        RST.IsRequirementAssignedActive,
        RST.RequirementAssignDate,
        RST.IsPrimary
    FROM RequirementAssignTxn RST WITH (NOLOCK)
    INNER JOIN UserMaster UM WITH (NOLOCK)
        ON RST.UserID = UM.UserID
    INNER JOIN RoleMaster RLM WITH (NOLOCK)
        ON RLM.RoleID = UM.RoleID
    WHERE RLM.CompanyUserTypeID = 1
) RST
    ON RST.RequirementID = RM.RequirementID;

  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

