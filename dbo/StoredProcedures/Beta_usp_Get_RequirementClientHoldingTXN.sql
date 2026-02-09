CREATE PROCEDURE [dbo].[Beta_usp_Get_RequirementClientHoldingTXN]    
 -- =============================================    
 -- Author: SHAILESH DESAI    
 -- Create date : 25/09/2019    
 -- Description : ClientHoldingTXN    
 -- Parameters : Exec [Usp_Get_ClientHoldingTXN] @ClientID=1    
 -- ============================================= 
--S,NO				Date				Name					Description
--1				23/05/2025			Srishti Gaur			Added a inner join 	UserCompanyTxn to show users bind at client as sdm
-- ============================================= 
--DECLARE  
 @CompanyID TINYINT   
 ,@ClientID INT   
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  Select DISTINCT 
  CHT.UserID    
  ,UM.DisplayUserName AS UserName    
  ,CHT.IsPrimary    
  ,CASE WHEN CHT.RoleID IN(2,32,33) THEN 2     
   WHEN CHT.RoleID IN(14,13) THEN 14     
   WHEN CHT.RoleID IN(11,12,27,29) THEN 11 ELSE 0 END AS RoleID    
   FROM ClientHoldingTxn CHT WITH(NOLOCK)    
   INNER JOIN UserMaster UM WITH(NOLOCK) ON CHT.UserID = UM.UserID 
   INNER JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID = CHT.UserID
   WHERE UCT.CompanyID=@CompanyID     
   AND ClientID = @ClientID    
   AND CHT.IsActive = 1    
   --AND CHT.IsPrimary = 1    
    
  SET NOCOUNT OFF;    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

