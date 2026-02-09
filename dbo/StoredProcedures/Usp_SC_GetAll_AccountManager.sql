  
    
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_AccountManager]    
-- =============================================    
-- Author:  Sunil Patel    
-- Create date: 15th Sept 2022    
-- Description: Account Manager detail by its Client ID    
-- Parameters: 

--Exec [Usp_SC_GetAll_AccountManager] 278,1,14 
--Exec [Usp_SC_GetAll_AccountManager] 278,1,1 
/*
S.No.		Date		Name		Desciption   
1		03-Jun-2025		Aravindhan	Commented IsSupportProvider Dependancy		
*/
 
-- =============================================    
@ClientId INT = 0,    
@IsSupportSource BIT = 0  ,
@CompanyID INT = 1
AS    
BEGIN    
    BEGIN TRY    
        SET NOCOUNT ON;    
  
 DECLARE @EmployerAccountManager INT=0;  
    DECLARE @AccountManager INT=0;  
 DECLARE @SrAccountManager INT=0;  
 DECLARE @JrAccountManager INT=0;  
  
 SELECT @AccountManager=KeyValue FROM Appconfig WITH(NOLOCK) WHERE KeyText='Role.AccountManger'  
 SELECT @JrAccountManager=KeyValue FROM Appconfig WITH(NOLOCK) WHERE KeyText='Role.JrAccountManger'   
 SELECT @SrAccountManager=KeyValue FROM Appconfig WITH(NOLOCK) WHERE KeyText='Role.SrAccountManger'   
 SELECT @EmployerAccountManager=KeyValue FROM Appconfig WITH(NOLOCK) WHERE KeyText='EmployerRole.AccountManager'  
   
 --Employer AM    
  select  UM.UserID,DisplayUserName from ManageUserRoleTxn  MURT WITH (NOLOCK)     
  INNER JOIN  UserMaster UM WITH (NOLOCK) ON MURT.UserID = UM.UserID    
  WHERE MURT.RoleID=@EmployerAccountManager AND  MURT.ClientID = @ClientId    
  AND um.IsActive=1    
    
  UNION    
    
  --RANGAM AM    
  SELECT DISTINCT UM.UserID,DisplayUserName     
   FROM UserMaster UM WITH (NOLOCK)     
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK)     
     ON um.UserID=uct.UserID     
    INNER JOIN RoleMaster RM WITH (NOLOCK)     
     ON RM.RoleID=UM.RoleID    
   WHERE uct.CompanyID=@CompanyID        
    AND UM.RoleID IN (@AccountManager,@JrAccountManager,@SrAccountManager)    
    AND um.IsActive=1    
    AND uct.IsActive=1    
   -- AND @IsSupportSource=1    
     
    END TRY    
    BEGIN CATCH    
        EXEC dbo.Usperrorhandling;    
    END CATCH;    
END;

GO

