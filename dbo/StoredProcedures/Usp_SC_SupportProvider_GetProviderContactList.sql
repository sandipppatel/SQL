  
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetProviderContactList]           
-- =============================================                            
-- Author  : Ravisha Joshi                          
-- Create date : 08-Oct-2024                            
-- Description : Get all primary contact list for SupportProviderID                           
-- EXEC command : EXEC Usp_SC_SupportProvider_GetProviderContactList 4646,1,10            
/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.      UpdatedDate              UpdatedBy                  Description
1.         27-Jun-2025           	Ravisha                    Add IsActive in select
----------------------------------------------------------------------------------------------------
*/               
@SupportProviderID INT = 0,            
@PageNo INT = 0,            
@PageSize INT = 0,            
@OrderBy VARCHAR(100) = 'DisplayUserName',            
@SortOrder BIT = 0 --Asc=0 ,desc=1             
AS                            
BEGIN                                    
 BEGIN TRY                                 
  SET NOCOUNT ON;              
  DECLARE @firstRecord INT              
              
  SET @firstRecord = (@pageNo - 1) * @pageSize                
              
  SELECT            
   spct.SupportProviderContactTxnID              
   ,spct.ContactPersonName  AS DisplayUserName            
   ,spct.Email AS UserEmail            
   ,spct.OfficeNumber AS PhoneNumber             
   ,spct.Fax              
   ,am.Address1              
   ,am.ZIPCode              
   ,am.ZIPCodeID              
   ,isnull(am.CityName,'')+','+isnull(am.StateShortName,'') AS FullAddress            
   ,spct.SupportProviderID        
   ,spct.UserID  
   ,UM.IsActive
   ,COUNT(1) OVER() AS TotalCount  
  FROM SupportProviderContactTxn spct WITH (NOLOCK)
  INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = spct.UserID
  LEFT JOIN dbo.vw_sc_AddressDetail am WITH (NOLOCK)              
            ON am.AddressID = spct.AddressID           
  WHERE spct.SupportProviderID = @SupportProviderID -- AND spct.IsActive = 1          
  ORDER BY CASE               
   WHEN @OrderBy = 'DisplayUserName'              
   AND @SortOrder = 0              
   THEN ContactPersonName              
   END ASC              
   ,CASE               
   WHEN @OrderBy = 'Email'              
   AND @SortOrder = 1              
   THEN Email              
   END DESC OFFSET @firstRecord ROWS              
              
  FETCH NEXT @pageSize ROWS ONLY              
  OPTION (RECOMPILE);              
            
  SET NOCOUNT OFF;                            
 END TRY                                 
 BEGIN CATCH                                 
 IF @@TRANCOUNT > 0                                 
 BEGIN                                 
 ROLLBACK TRANSACTION;                                 
 END;                                 
 EXEC dbo.Usperrorhandling;                                 
 END CATCH;                                 
END;

GO

