CREATE PROCEDURE [dbo].[Beta_usp_GetAll_UserByRoleBasedOnClient]        
/*        
Author  : Neal T - Modified        
Updated NO  : 4/22/2022        
Description : Retrive the EXEC [Beta_usp_GetAll_UserByRoleBasedOnClient] 278, 1, 11, 0        
DECLARE        
-- exec Beta_usp_GetAll_UserByRoleBasedOnClient 190,14,2,7,null        
*/        
--DECLARE      
 @ClientID INT= 0        
 ,@CompanyID TINYINT=1        
 ,@RoleID INT= 0        
 ,@ClientAccountTypeID INT=0        
 ,@IsPrimary BIT=NULL        
         
AS        
BEGIN        
 BEGIN TRY        
        
 IF @RoleID=0        
  BEGIN        
   SET @RoleID=NULL        
  END        
         
         
 IF @ClientAccountTypeID=0        
  BEGIN        
   SET @ClientAccountTypeID=NULL        
  END        
  IF @RoleID <> 11         
  BEGIN        
          
  Select ClientHoldingTxnID        
      ,cht.ClientID        
      ,cht.UserID        
      ,cht.RoleID        
      ,cht.IsPrimary        
      ,UMM.DisplayUserName        
    from ClientHoldingTxn cht WITH (NOLOCK)         
    INNER JOIN UserMaster UMM WITH (NOLOCK) ON UMM.UserID = cht.UserID     
    INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = UMM.UserID     
    WHERE cht.ClientID = @ClientID    
	AND uct.ClientAccountTypeID=@ClientAccountTypeID
    AND cht.RoleID = @RoleID        
    AND cht.IsActive = 1        
    AND(@IsPrimary IS NULL OR ISNULL(cht.IsPrimary, 0) = @IsPrimary)        
    AND uct.CompanyID = @CompanyID         
    ORDER BY UMM.DisplayUserName ASC         
   END        
   ELSE        
   BEGIN        
  -- Select 'assaassaasas'        
    ;With AA as (        
    Select ClientHoldingTxnID        
        ,cht.ClientID        
        ,cht.UserID        
        ,cht.RoleID        
        ,cht.IsPrimary        
        ,UMM.DisplayUserName AS UserName        
      from ClientHoldingTxn cht WITH (NOLOCK)         
      INNER JOIN UserMaster UMM WITH (NOLOCK) ON UMM.UserID = cht.UserID     
      INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = UMM.UserID        
      WHERE cht.ClientID = @ClientID         
       AND uct.ClientAccountTypeID=@ClientAccountTypeID
	   AND cht.RoleID = @RoleID        
       AND cht.IsActive = 1        
       AND uct.CompanyID = @CompanyID  
    AND  CHT.CompanyID=1  
       AND (@IsPrimary IS NULL OR ISNULL(cht.IsPrimary, 0) = @IsPrimary)        
        
    )            
   SELECT ClientHoldingTxnID,ClientID,UserID, RoleID, IsPrimary, UserName DisplayUserName        
   FROM AA        
   UNION           
   Select 1 ClientHoldingTxnID        
        ,@ClientID as ClientID        
        ,UMM.UserID        
        ,11 as RoleID        
        ,CAST(0 as bit) as IsPrimary        
        ,UMM.DisplayUserName AS UserName        
     FROM  UserMaster UMM WITH (NOLOCK)    
 INNER JOIN UserCompanyTxn uct WITH (NOLOCK) ON uct.UserID = UMM.UserID        
     WHERE UMM.Userid in (1479,1486,444,122,1314,1054,234,376,432,1701)       
      AND UMM.IsActive = 1        
      AND uct.ClientAccountTypeID=@ClientAccountTypeID
	  AND UCT.CompanyID = @CompanyID        
      And UMM.DisplayUserName not in (Select UserName FROM AA WHERE RoleID = 11 )        
        
      ORDER BY UserName ASC        
        
        
   END        
        
 END TRY        
        
 BEGIN CATCH        
  EXEC uspErrorHandling        
 END CATCH;        
END

GO

