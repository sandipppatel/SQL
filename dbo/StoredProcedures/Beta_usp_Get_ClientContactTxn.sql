
    
    
CREATE PROCEDURE [Beta_usp_Get_ClientContactTxn]    
 -- =============================================    
 -- Author: HARESH KYADA    
 -- Create date : 09/21/2017    
 -- Description : ClientContactTxn for individual ClientContactTxnID    
 --Parameters : Exec [Usp_Get_ClientContactTxn] @ClientContactTxnID=1    
 -- ============================================= 
  /*      
 Change History      
 Sr,No       Name          Date           Changes       
 1)      Srishti Gaur    19 JUNE 2024   Get LinkedInURL from Table    
 =============================================      
 */  
 @CompanyID TINYINT=NULL,    
 @ClientContactTxnID INT = 0    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  SELECT ClientContactTxnID    
   ,ClientID    
   ,ClientContactName    
   ,Email    
   ,ContactNumber=stuff(stuff(ContactNumber, 4, 0, '-'), 8, 0, '-')    
   ,Title     
   ,IsActive    
   ,AM.Address1    
   ,AM.ZIPCode    
   ,AM.MainAddress    
   ,CityName    
   ,StateName    
   ,StateShortName    
   ,CountryName=CASE WHEN CCT.CountryID=1 THEN 'United States' ELSE CountryName END    
   ,CountryShortName 
   ,CCT.LinkedInURL
  FROM ClientContactTxn CCT WITH (NOLOCK)    
  LEFT OUTER JOIN Beta_vw_AddressDetail AM  WITH (NOLOCK)     
   ON AM.AddressID= CCT.AddressID    
  WHERE CCT.CompanyID=@CompanyID AND ClientContactTxnID = @ClientContactTxnID    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

