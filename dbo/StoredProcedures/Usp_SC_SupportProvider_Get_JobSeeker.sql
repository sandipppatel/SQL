        
CREATE PROCEDURE [dbo].[Usp_SC_SupportProvider_Get_JobSeeker]            
-- =============================================           
/*           
Author   : Shilpa Kulkarni          
Created date : 12 AUG 2024           
Description  : Get job seeker details           
Parameter  : EXEC [Usp_SC_SupportProvider_Get_JobSeeker] 32,1           
                
*/           
  ----------------------------------------------------------------------------------------------------------------------          
-- Change History          
----------------------------------------------------------------------------------------------------------------------          
--Sr.No  Updated date  Updated By  Description           
-- 1.  04 June 2025 Ravisha  Add IsActive in select statement       
-- 2 18.12.2025  Suchit  CandidateProgramStatusMasterID added  
-- =============================================           
 @SupportProviderID INT          
,@CandidateID INT         
           
AS           
    BEGIN           
        BEGIN TRY           
            SET NOCOUNT ON;           
           
   --IF OBJECT_ID('dbo.TempHoldSupportProviderJobSeeker', 'U') IS NOT NULL            
   --DROP TABLE dbo.TempHoldSupportProviderJobSeeker;               
            
            SELECT CM.CandidateID ,    
   cps.CandidateProgramStatusMasterID  
   ,SPCC.IsActive      
    ,CM.Prefix           
    ,CandidateName=ISNULL(CM.FirstName,'')+' '+ISNULL(CM.LastName,'')           
    ,CM.Email           
    ,CM.Mobile             
    ,Birthdate = CONVERT(VARCHAR, NULLIF(CM.Birthdate, ''), 101)           
    ,HRBirthdate = CONVERT(VARCHAR, NULLIF(CM.Birthdate, ''), 101)           
    ,CM.ProfileUpdatedOn           
    ,CM.ProfileUpdateDateByCandidate            
    ,CM.CountryID            
    --,CM.CityID           
    ,CM.Over18Age           
    ,CM.CreatedDate            
    ,CM.ModifiedDate           
    ,Relocation=CASE WHEN CM.Relocation=1 THEN 'Yes' ELSE 'No' END           
    ,CM.IsRangamDirectContact           
    ,IsRestrctForApplyJobs=CASE WHEN CM.ClientID IS NOT NULL AND CM.OtherClientJobRestrictTime > GETDATE() THEN 1 ELSE 0 END           
    ,CM.OtherClientJobRestrictTime           
    ,client.ClientName           
    ,CAPC.CandidateAlternatePointOfContactID           
    ,CAPC.ContactName           
    ,CAPC.ContactNumber           
    ,CAPC.RelationshipOfContact              
    ,CPC.IsEmail           
    ,CPC.IsPhone           
    ,CPC.IsOther           
    ,CPC.OtherText           
    ,CPC.AlternativeContactInfo           
    ,CPC.IsSMS           
              
    ,VD.AddressID           
    ,VD.Address1           
    ,VD.Address2           
    ,VD.ZIPCodeID           
    ,VD.ZIPCode           
    ,VD.CityID           
    ,VD.CityName           
    ,VD.StateID           
    ,VD.StateName           
    ,VD.StateShortName           
    ,ISNULL(VD.CountryName, CMM.CountryName) AS CountryName           
    ,VD.CountryShortName           
    ,MainAddress=VD.CityName + ', ' + VD.StateName + ' ' +VD.ZIPCode           
               
    ,FileName           
    ,FileExtension           
    ,FileType           
    ,FileContent           
              
    ,JobSearchPriorityText=ISNULL(JSPM.JobSearchPriorityText,'Unknown')           
    ,IsRelyOnPublicTransportation           
    ,WillingToTravelText=CASE WHEN CT.TravelID IS NULL THEN            
      CASE WHEN IsRelyOnPublicTransportation=1 THEN             
       'Travel willingness Unknown, Does rely on public transportation'            
      ELSE           
       'Travel willingness Unknown, Does not rely on public transportation'           
      END           
     WHEN CT.TravelID IN(2,3,4,5) THEN            
      CASE WHEN IsRelyOnPublicTransportation=1 THEN            
       'Willing to Travel '+WillingToTravelText+', Does rely on public transportation'            
      ELSE           
       'Willing to Travel '+WillingToTravelText+', Does not rely on public transportation'           
      END           
     ELSE            
      CASE WHEN IsRelyOnPublicTransportation=1 THEN            
       WillingToTravelText+', Does rely on public transportation'            
      ELSE           
       WillingToTravelText+', Does not rely on public transportation'           
      END           
     END      
           
    ,CAT.AccomodationID           
    ,CAT.CandidateNotes           
    ,CAT.IsAccomodationRequired           
    ,AccomodationText=ISNULL(AM.AccomodationText,'Unknown')           
           
    ,CS.MinSalary           
    ,CS.IsNegotiable           
    ,CS.PayRateTypeID           
    ,Cs.CurrencyID           
    ,CurrencyCode=currency.Code            
    ,PTM.PayRateTypeText           
                 
    ,ReferredName=ISNULL(ReferredName,'No Client referral')           
    ,ReferredEmail           
    ,ReferredPhone           
    ,ReferredRelationship           
    ,CR.ClientID AS ReferredClientID           
           
    -- ,CCC.IsActive           
    -- ,CCC.StatusID           
    ,IsHired=CASE WHEN hired.CandidateID>0 THEN 1 ELSE 0 END           
    -- ,RequirementJobTitleText=ReqJTM.JobTitleText           
    -- ,Req.RequirementID           
           
    ,AssignUsers=ISNULL(STUFF((SELECT CONCAT(', ', DisplayUserName)            
     FROM  SupportProviderCandidateAssignTxn   spCAT WITH(NOLOCK)           
     INNER JOIN UserMaster UM WITH(NOLOCK)           
      ON UM.UserID= spCAT.UserID           
     WHERE spCAT.SupportProviderID=@SupportProviderID          
      AND UM.SupportProviderID=@SupportProviderID           
      AND IsCandidateAssignActive=1 -- assign is active then select           
      AND CandidateID=CM.CandidateID           
     FOR XML PATH('')), 1, 1, ''),'No one')           
           
    ,PreferredWorkType=ISNULL(STUFF((SELECT CONCAT(', ', DisplayCaption)            
     FROM CandidateWorkTypeTxn CWT WITH(NOLOCK)            
     INNER JOIN RemoteOptionTypeMaster ROM WITH(NOLOCK)            
      ON ROM.RemoteOptionTypeID=CWT.RemoteOptionTypeID           
     WHERE CandidateID=CM.CandidateID           
     FOR XML PATH('')), 1, 1, ''),'None')           
    ,PreferredJobType=ISNULL(STUFF((SELECT CONCAT(', ', JobTypeText)            
     FROM CandidateJobtypeTxn CJT WITH(NOLOCK)            
     INNER JOIN JobTypeMaster JTM WITH(NOLOCK)            
      ON JTM.JobTypeID=CJT.JobTypeID           
     WHERE CandidateID=CM.CandidateID           
     FOR XML PATH('')), 1, 1, ''),'None')           
    ,PreferredCategories=ISNULL(STUFF((SELECT CONCAT(', ', CCM.CandidateCategoryName)           
     FROM CandidateCategoryTxn CCT WITH(NOLOCK)           
     INNER JOIN CandidateCategoryMaster CCM WITH(NOLOCK)           
      ON CCM.CandidateCategoryMasterID=CCT.CandidateCategoryMasterID             
     WHERE CandidateID=CM.CandidateID            
     FOR XML PATH('')), 1, 1, ''),'None')           
               
    ,DesiredJobTitles=ISNULL(STUFF((SELECT CONCAT(', ', JobTitleText)                
     FROM CandidateDesiredJobTitleTxn CJT WITH(NOLOCK)            
     INNER JOIN JobTitleMaster JTM WITH(NOLOCK)           
      ON JTM.JobTitleID=CJT.JobTitleID           
     WHERE CandidateID=CM.CandidateID            
     FOR XML PATH('')), 1, 1, ''),'None')           
    ,DesiredJobTypes=ISNULL(STUFF((SELECT CONCAT(', ', JobTypeText)            
     FROM CandidateJobtypeTxn CT WITH(NOLOCK)            
     INNER JOIN JobTypeMaster JTM WITH(NOLOCK)           
      ON JTM.JobTypeID=CT.JobTypeID           
     WHERE CandidateID=CM.CandidateID            
     FOR XML PATH('')), 1, 1, ''),'None')           
           
    ,PreferredLocation=ISNULL(STUFF((SELECT CONCAT('; ', CMZ.CityName+', '+SMZ.StateShortName+', '+ZM.ZIPCode           
      ,CITYM.CityName+', '+SMC.StateShortName           
      ,SM.StateName+', '+SM.StateShortName,cm.CountryName)           
     FROM CandidateRelocation CR WITH(NOLOCK)            
     LEFT JOIN ZIPCodeMaster ZM WITH(NOLOCK)            
      ON ZM.ZIPCodeID = CR.ZIPCodeID            
     LEFT JOIN CityMaster CMZ WITH(NOLOCK)            
      ON CMZ.CityID=ZM.CityID           
     LEFT JOIN StateMaster SMZ WITH(NOLOCK)            
      ON SMZ.StateID=CMZ.StateID           
     LEFT JOIN CityMaster CITYM WITH(NOLOCK)            
      ON CITYM.CityID = CR.CityID            
     LEFT JOIN StateMaster SMC WITH(NOLOCK)            
      ON SMC.StateID=CITYM.StateID           
     LEFT JOIN StateMaster SM WITH(NOLOCK)            
      ON SM.StateID = CR.StateID            
     LEFT JOIN CountryMaster CM WITH(NOLOCK)            
      ON CM.CountryID = CR.CountryID           
     WHERE CR.CandidateID=@CandidateID           
     FOR XML PATH('')), 1, 1, ''),'None')           
   INTO #temp--TempHoldSupportProviderJobSeeker           
   FROM CandidateMaster CM WITH(NOLOCK)            
   LEFT JOIN ClientMaster client WITH(NOLOCK)           
    ON client.ClientID=CM.ClientID           
   LEFT JOIN CountryMaster CMM WITH(NOLOCK)            
    ON  CM.CountryID = CMM.CountryID           
   LEFT JOIN CandidateAlternatePointOfContact CAPC WITH(NOLOCK)           
    ON CAPC.CandidateID=CM.CandidateID           
   LEFT JOIN CandidatePreferredCommunication CPC WITH(NOLOCK)           
    ON CPC.CandidateID=CM.CandidateID           
   LEFT JOIN CandidateContactTxn CCT WITH(NOLOCK)           
    ON CCT.CandidateID=CM.CandidateID           
   LEFT JOIN vw_SC_Beta_AddressDetail VD WITH(NOLOCK)           
    ON VD.AddressID=CCT.AddressID           
   LEFT JOIN CandidateProfileImage CPI WITH(NOLOCK)           
    ON CPI.CandidateID=CM.CandidateID           
   LEFT JOIN CandidateJobSearchPriority CJP WITH(NOLOCK)           
    ON CJP.CandidateID=CM.CandidateID           
   LEFT JOIN JobSearchPriorityMaster JSPM WITH(NOLOCK)           
    ON JSPM.JobSearchPriorityID=CJP.JobSearchPriorityID           
   LEFT JOIN CandidateTravel CT WITH(NOLOCK)           
    ON CT.CandidateID=CM.CandidateID           
   LEFT JOIN TravelMaster travel WITH(NOLOCK)           
    ON travel.TravelID=CT.TravelID           
   LEFT JOIN CandidateAccomodationTxn CAT WITH(NOLOCK)           
    ON CAT.CandidateID=CM.CandidateID           
   LEFT JOIN AccomodationMaster AM WITH(NOLOCK)           
    ON AM.AccomodationID=CAT.AccomodationID           
   LEFT JOIN CandidateSalary CS WITH(NOLOCK)           
    ON CS.CandidateID=CM.CandidateID           
   LEFT JOIN CurrencyMaster currency WITH(NOLOCK)           
    ON currency.CurrencyID=CS.CurrencyID           
   LEFT JOIN PayRateTypeMaster PTM WITH(NOLOCK)           
    ON PTM.PayRateTypeID=CS.PayRateTypeID           
   LEFT JOIN CandidateReferral CR WITH(NOLOCK)           
    ON CR.CandidateID = CM.CandidateID           
   LEFT JOIN vw_SC_HiredCandidateList hired           
    ON hired.CandidateID=CM.CandidateID         
 LEFT JOIN SupportProviderCandidateConnection SPCC WITH(NOLOCK)       
  ON SPCC.CandidateID = CM.CandidateID AND SPCC.SupportProviderID = @SupportProviderID   
  OUTER APPLY (  
    SELECT TOP 1 *  
    FROM CandidateProgramStatusTxn cps  
    WHERE cps.CandidateID = CM.CandidateID  
    ORDER BY cps.CreatedDate DESC  
) cps  
  
   -- LEFT JOIN RequirementMaster req WITH(NOLOCK)           
   --  ON req.RequirementID=hired.RequirementID           
   -- LEFT JOIN JobTitleMaster ReqJTM WITH(NOLOCK)           
   --  ON ReqJTM.JobTitleID=req.JobTitleID                              ---  To Do          
           
    SELECT * FROM #temp WITH(NOLOCK)            
    WHERE CandidateID=@CandidateID           
           
    DROP TABLE #temp           
               
      END TRY           
        BEGIN CATCH           
            EXEC uspErrorHandling;           
        END CATCH;           
    END;

GO

