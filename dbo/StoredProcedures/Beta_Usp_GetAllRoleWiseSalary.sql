  
CREATE PROCEDURE [Beta_Usp_GetAllRoleWiseSalary]  
  
/*  
 Author  : Shailesh Desai  
 Created date: 01-May-2020  
 Description : Get All Role Wise SalaryFor User  
  Parameters : Exec [Beta_Usp_GetAllRoleWiseSalary] 1
   
*/  
  
--Declare  
@CompanyID TINYINT = 0  
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;   
  
  
    Select SalaryID  
     ,Year  
     ,Amount  
     ,RM.RoleName  
     ,CreatedBy  
     ,rsm.CreatedDate  
     ,UM.DisplayUserName AS UserName  
    from RoleWiseSalaryMaster RSM  
    INNER JOIN RoleMaster RM WITH(NOLOCK) ON RM.RoleID = RSM.RoleID  
    INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = RSM.CreatedBy  
    WHERE RSM.CompanyID=@CompanyID                 
  
              
             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC uspErrorHandling;  
         END CATCH;  
     END;

GO

