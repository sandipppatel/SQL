CREATE PROCEDURE [Beta_usp_Get_UserAccount]   
 -- =============================================    
 ----[Beta_usp_Get_UserAccount]   92083,1,10,'',1,1 
  
 -- =============================================    
 @UserID INT = 0    
 ,@PageNo INT = 1  
 ,@PageSize INT = 0  
 ,@SearchString VARCHAR(500) = NULL  
 ,@OrderBy VARCHAR(50) = 'ClientAccountName'  
 ,@SortBy BIT = 0 --Asc=0 ,desc=1  
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
 
    
    
  SELECT  uct.UserCompanyTxnID    
    ,uct.UserID    
    ,uct.IsDefaultLogin    
    ,uct.IsActive    
    ,uct.ClientAccountTypeID    
    ,uct.CompanyID    
    ,CM.CompanyName    
    ,CM.CompanyCode      
    ,c.FromEmailID    
    ,FromEmail=c.Email    
    ,SMTPUserName=c.UserName    
    ,SMTPPassword=c.Password      
    ,csm.CompanyServerID    
    ,SMTPServerName=csm.ServerName    
    ,SMTPPort=csm.Port    
    ,csm.IsSSLRequired    
    ,cat.ClientAccountTypeID    
    ,cat.ClientAccountName     
        
      
  FROM UserCompanyTxn uct WITH (NOLOCK)    
   INNER JOIN ClientAccountType cat WITH (NOLOCK) ON cat.ClientAccountTypeID=uct.ClientAccountTypeID    
   INNER JOIN FromEmailMaster c WITH (NOLOCK) ON c.fromemailId=uct.fromEmailID    
   INNER JOIN CompanyServerMAster CSM WITH (NOLOCK) ON CSM.CompanyServerID=c.CompanyServerID    
   LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=uct.CompanyID      
   INNER JOIN usermaster um WITH (NOLOCK) ON um.userId=uct.userID    
  WHERE UM.UserID = @UserID    
    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

