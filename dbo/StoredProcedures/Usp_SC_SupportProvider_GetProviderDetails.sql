  
                  
            
CREATE PROCEDURE[Usp_SC_SupportProvider_GetProviderDetails]                      
                      
-- =============================================                      
-- Author  : Ravisha Joshi                    
-- Create date : 03-Oct-2024                      
-- Description : Get all organization details by SupportProviderID                     
-- EXEC command : EXEC Usp_SC_SupportProvider_GetProviderDetails 4657                     
                      
-- =============================================                      
@SupportProviderID INT = 0            
AS                      
BEGIN                              
 BEGIN TRY                           
  SET NOCOUNT ON;            
                      
  IF(@SupportProviderID IS NOT NULL)                      
  BEGIN               
   DECLARE @OtherEduCategoryComment NVARCHAR(600) = NULL, @OtherGovtCategoryComment NVARCHAR(600) = NULL, @OtherSPCategoryComment NVARCHAR(600) = NULL            
                   
   SET @OtherEduCategoryComment = (SELECT TOP 1 ect.Comment            
    FROM EducationCategoryMaster ecm WITH (NOLOCK)              
    INNER JOIN SupportProviderEducationCategoryTxn ect WITH(NOLOCK) ON  ecm.EducationCategoryID = ect.EducationCategoryID            
    WHERE EducationCategoryText = 'Other' and ect.SupportProviderID = @SupportProviderID)            
            
   SET @OtherGovtCategoryComment = (SELECT TOP 1 gact.Comment            
    FROM GovtAgencyCategoryMaster gacm WITH (NOLOCK)              
    INNER JOIN SupportProviderGovtAgencyCategoryTxn gact WITH(NOLOCK) ON  gacm.GovtAgencyCategoryID = gact.GovtAgencyCategoryID            
    WHERE gacm.GovtAgencyCategoryText = 'Other' and gact.SupportProviderID = @SupportProviderID)            
            
   SET @OtherSPCategoryComment = (SELECT TOP 1 pct.Comment            
    FROM ProviderCategoryMaster pcm WITH (NOLOCK)              
    INNER JOIN SupportProviderCategoryTxn pct WITH(NOLOCK) ON  pcm.ProviderCategoryID = pct.ProviderCategoryID            
    WHERE ProviderCategoryText = 'Other' and pct.SupportProviderID = @SupportProviderID)  ;          
                         
   SELECT TOP 1                 
     spm.SupportProviderID,          
     spm.CompanyTypeID,                        
     spm.SupportProviderName AS CompanyName,                         
     AM.Address1 AS StreetAddress,                      
     AM.CountryID,                      
     ZCM.ZIPCode,            
     COUNTRYM.CountryName AS CountryName,      
     isnull(am.CityName,'')+','+isnull(am.StateShortName,'') as ZipAddress,     
     am.MainAddress,  
     spm.SupportProviderCode,          
     spm.IsActive,          
     spm.ServiceOfferID,          
     spm.IsVerify ,          
     spm.Comments,          
     VerifyBy =       
  CASE      
  WHEN spm.IsVerify IS NULL      
  THEN NULL      
   ELSE      
  umV.DisplayUserName + ' (' + umV.UserEmail + ')'      
   END,          
     spm.VerifyDate AS VerifiedDate,          
     spm.SupportProviderTypeID,          
     spm.AboutSupportProvider as AboutCompany,          
     spm.RCIUserID,          
     Email = (SELECT TOP 1 UserEmail FROM UserMaster um WITH(NOLOCK) WHERE um.UserID = spm.RCIUserID),        
     CreatedBy = umc.DisplayUserName + ' (' + umc.UserEmail + ')',          
     spm.CreatedDate,          
     spm.ModifiedBy,          
     spm.ModifiedDate,          
     spm.IsVMP,          
     spm.RestrictVisibility,                    
     spCW.WebsiteText AS Website ,          
     @OtherEduCategoryComment AS OtherEducation,          
     @OtherGovtCategoryComment AS Department,          
     @OtherSPCategoryComment AS OtherProviderCategory,           
            STUFF (          
                    (          
                        SELECT ','+CAST(spbt.BusinessTypeID AS VARCHAR(4))          
                        FROM SupportProviderBusinessTypeTxn spbt WITH(NOLOCK)          
                        WHERE spbt.SupportProviderID = spm.SupportProviderID          
                        ORDER BY spbt.SupportProviderBusinessTypeTxnID          
                    FOR XML PATH(''), TYPE          
                    ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS BusinessTypeIDs,                   
            STUFF (          
                    (          
                        SELECT ','+CAST(spps.PopulationSupportID AS VARCHAR(4))          
                        FROM SupportProviderPopulationSupportTxn spps WITH(NOLOCK)          
                        WHERE spps.SupportProviderID = spm.SupportProviderID          
                        ORDER BY spps.SupportProviderPopulationSupportTxnID          
                        FOR XML PATH(''), TYPE          
                    ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS PopulationSupportIDs,        
    STUFF (          
                        (          
                            SELECT ','+CAST(spec.EducationCategoryID AS VARCHAR(4))          
                            FROM SupportProviderEducationCategoryTxn spec WITH(NOLOCK)          
                            WHERE spec.SupportProviderID = spm.SupportProviderID          
                            ORDER BY spec.EducationCategoryTxnID          
                            FOR XML PATH(''), TYPE          
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS EducationCategoryIDs,          
     STUFF (          
                        (          
                            SELECT ','+CAST(gact.GovtAgencyCategoryID AS VARCHAR(4))          
       FROM SupportProviderGovtAgencyCategoryTxn gact WITH(NOLOCK)          
                            WHERE gact.SupportProviderID = spm.SupportProviderID          
                            ORDER BY gact.SupportProviderGovtAgencyCategoryTxnID          
                            FOR XML PATH(''), TYPE          
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS GovtAgencyCategoryIDs,          
    STUFF (          
                        (          
                            SELECT ','+CAST(pct.ProviderCategoryID AS VARCHAR(4))          
                            FROM SupportProviderCategoryTxn pct WITH(NOLOCK)          
                            WHERE pct.SupportProviderID = spm.SupportProviderID          
                            ORDER BY pct.SupportProviderCategoryTxnID          
                            FOR XML PATH(''), TYPE          
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS ProvidersCategoryIDs,          
    STUFF (          
                        (          
                            SELECT ','+CAST(rst.RegionServedID AS VARCHAR(4))          
                            FROM SupportProviderRegionServedTxn rst WITH(NOLOCK)          
                            WHERE rst.SupportProviderID = spm.SupportProviderID          
                            ORDER BY rst.RegionServedTxnID          
                            FOR XML PATH(''), TYPE          
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS RegionServedIDs,          
    STUFF (          
                        (          
                            SELECT ','+CAST(slt.SupportLevelID AS VARCHAR(4))          
                            FROM SupportProviderSupportLevelTxn slt WITH(NOLOCK)          
                            WHERE slt.SupportProviderID = spm.SupportProviderID          
                            ORDER BY slt.SupportLevelTxnID          
       FOR XML PATH(''), TYPE          
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS SupportLevelIDs,          
    STUFF (          
                        (          
                            SELECT ','+CAST(cct.CertificationsID AS VARCHAR(4))          
                            FROM SupportProviderCertificationTxn cct WITH(NOLOCK)          
                            WHERE cct.SupportProviderID = spm.SupportProviderID          
                            ORDER BY cct.SupportProviderCertificationTxnID        
                            FOR XML PATH(''), TYPE          
                        ).value('.', 'VARCHAR(MAX)'), 1, 1, SPACE(0)) AS CertificationIDs         
   FROM            
    SupportProviderMaster spm WITH(NOLOCK)           
 LEFT JOIN  UserMaster umC WITH(NOLOCK) ON umC.UserID = spm.CreatedBy      
 LEFT JOIN UserMaster umV WITH(NOLOCK) ON umV.UserID = spm.VerifyBY      
   LEFT JOIN SupportProviderAddressTxn spA WITH(NOLOCK) ON spA.SupportProviderID = spm.SupportProviderID                   
   LEFT JOIN vw_sc_AddressDetail AM WITH(NOLOCK) ON AM.AddressID = spA.AddressID                      
   LEFT JOIN ZipCodeMaster ZCM WITH(NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                    
   LEFT JOIN SupportProviderWebsite spCW WITH(NOLOCK) ON spCW.SupportProviderID   = spm.SupportProviderID                       
   LEFT JOIN CountryMaster COUNTRYM WITH (NOLOCK) ON AM.CountryID = COUNTRYM.CountryID                      
   WHERE           
    spm.SupportProviderID = @SupportProviderID              
                      
    END                      
                      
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

