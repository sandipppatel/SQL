CREATE PROCEDURE [dbo].[Usp_SC_SupportProvider_Get_OrganizationDetailsByUserId]            
            
-- =============================================            
-- Author  : Shilpa Kulkarni          
-- Create date : 14-May-2024            
-- Description : Get all organization details by user ID            
-- EXEC command : EXEC Usp_SC_SupportProvider_Get_OrganizationDetailsByUserId 12433           
            
-- =============================================            
@UserID INT = 0            
            
AS            
BEGIN            
 SET NOCOUNT ON;            
 DECLARE @SupportProviderID INT = 0;            
          
 SELECT @SupportProviderID = SupportProviderID FROM USerMaster WITH(NOLOCK) WHERE UserID = @UserID      
            
 IF(@UserID IS NOT NULL)            
 BEGIN            
  
  SELECT      
   UM.UserID AS UserID,               
   spm.SupportProviderName AS CompanyName,               
   AM.Address1 AS StreetAddress,            
   AM.CountryID AS CountryID,            
   ZCM.ZIPCode AS ZIPCode,            
   COUNTRYM.CountryName AS CountryName,            
   SSD.OfficeNumber AS PhoneNumber,            
   spCW.WebsiteText AS Website  
   ,point.UserEmail AS Email,           
   point.DisplayUserName AS PointOfContact
  FROM SupportProviderUserTxn spu         
   INNER JOIN [dbo].[UserMaster] UM WITH (NOLOCK) ON spu.UserID = UM.USERID         
   INNER JOIN SupportProviderMaster spm WITH(NOLOCK) ON spm.SupportProviderID = spu.SupportProviderID         
   LEFT JOIN SupportProviderAddressTxn spA WITH(NOLOCK) ON spA.SupportProviderID = spm.SupportProviderID         
   LEFT JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = spA.AddressID            
   LEFT JOIN ZipCodeMaster ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID            
               
   LEFT JOIN SupportProviderWebsite spCW WITH(NOLOCK) ON spCW.SupportProviderID   = spm.SupportProviderID             
   LEFT JOIN CountryMaster COUNTRYM WITH (NOLOCK) ON AM.CountryID = COUNTRYM.CountryID 
   LEFT JOIN (select MIN(SupportProviderContactTxnID) as SupportProviderContactTxnID 
	,SupportProviderID from SupportProviderContactTxn SPC WITH(NOLOCK)
	
	WHERE SPC.IsActive=1 Group By SPC.SupportProviderID )

		as  spcontact ON spcontact.SupportProviderID=spm.SupportProviderID
	LEFT JOIN SupportProviderContactTxn SSD WITH(NOLOCK)
		ON SSD.SupportProviderContactTxnID=spcontact.SupportProviderContactTxnID
	LEFT JOIN UserMaster point WITH(NOLOCK) ON point.UserID = SSD.UserID  
   
      WHERE UM.UserID = @UserID                     
          
    -- Company Business Type Txn            
    SELECT SupportProviderBusinessTypeTxnID            
    ,SupportProviderID            
    ,BusinessTypeID             
    FROM SupportProviderBusinessTypeTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID             
            
    -- Education Category Txn            
    SELECT EducationCategoryTxnID ,SupportProviderID  ,EducationCategoryID  ,        
  CASE WHEN EducationCategoryID = 4  THEN Comment ELSE NULL END AS otherEducation        
    FROM SupportProviderEducationCategoryTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID            
          
 -- Govt Agency Category Txn            
    SELECT SupportProviderGovtAgencyCategoryTxnID  ,SupportProviderID ,GovtAgencyCategoryID ,          
 CASE WHEN GovtAgencyCategoryID = 3  THEN Comment ELSE NULL   END AS Department      
    FROM SupportProviderGovtAgencyCategoryTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID            
            
    -- Provider Category Txn            
    SELECT SupportProviderCategoryTxnId            
    ,SupportProviderID            
    ,ProviderCategoryID             
    FROM SupportProviderCategoryTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID     
            
     --Population Support Txn            
    SELECT SupportProviderPopulationSupportTxnID            
    ,SupportProviderID            
    ,PopulationSupportID             
 FROM SupportProviderPopulationSupportTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID            
            
    ---- RegionServedTxn            
    SELECT RegionServedTxnID            
    ,SupportProviderID            
    ,RegionServedID             
    FROM SupportProviderRegionServedTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID            
            
    -- Support Level Txn            
    SELECT SupportLevelTxnID            
    ,SupportProviderID            
    ,SupportLevelID             
    FROM SupportProviderSupportLevelTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID            
            
    -- CompanyCertificationTxn            
    SELECT SupportProviderCertificationTxnID            
    ,SupportProviderID            
    ,CertificationsID             
    FROM SupportProviderCertificationTxn WITH(NOLOCK) WHERE SupportProviderID=@SupportProviderID            
  END            
            
SET NOCOUNT OFF;            
END

GO

