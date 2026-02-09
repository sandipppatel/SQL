  
  
CREATE PROCEDURE [Beta_usp_Get_ClientHolding]  
 -- =============================================  
 -- Author: HARESH KYADA  
 -- Create date : 10/05/2017  
 -- Description : ClientHolding  
 --Parameters : Exec [Usp_Get_ClientHolding] @ClientID=1  
 -- =============================================  
 @CompanyID TINYINT=0  
 ,@ClientID INT = 0  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  --SELECT ClientID  
  -- ,ResourceCoordinatorID  
  -- ,AccountManagerID  
  -- ,TeamLeadID  
  -- ,BusinessDevelopmentManagerID  
  --FROM ClientHolding WITH (NOLOCK)  
  --WHERE CompanyID=@CompanyID AND ClientID = @ClientID
  
SELECT ClientID  
   ,AccountManagerID =(select AccountManagerID 
	FROM ClientHolding CH WITH (NOLOCK)  
   INNER JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID = CH.AccountManagerID
   WHERE UCT.CompanyID=@CompanyID 
   and ClientID = @ClientID)
   ,TeamLeadID=(select TeamLeadID 
	FROM ClientHolding CH WITH (NOLOCK)  
   INNER JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID = CH.TeamLeadID
   WHERE UCT.CompanyID=@CompanyID 
   and ClientID = @ClientID)
   ,BusinessDevelopmentManagerID=(select BusinessDevelopmentManagerID 
	FROM ClientHolding CH WITH (NOLOCK)  
   INNER JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID = CH.BusinessDevelopmentManagerID
   WHERE UCT.CompanyID=@CompanyID 
   and ClientID = @ClientID)
   ,ResourceCoordinatorID=(select ResourceCoordinatorID 
	FROM ClientHolding CH WITH (NOLOCK)  
   INNER JOIN UserCompanyTxn UCT WITH(NOLOCK) ON UCT.UserID = CH.ResourceCoordinatorID
   WHERE UCT.CompanyID=@CompanyID 
   and ClientID = @ClientID)
    FROM ClientHolding where  ClientID = @ClientID
   



 END TRY  
  
 BEGIN CATCH  
  EXEC dbo.Usperrorhandling  
 END CATCH;  
END

GO

