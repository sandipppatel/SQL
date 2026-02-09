CREATE PROCEDURE [Beta_Usp_Career_Get_JobDetails]          
         
/*          
Author  : DRASHTI PATEL          
Created ON. : 19th March 2019          
Description : Get Requirement Details for career site          
             
Parameter : exec [Beta_Usp_Career_Get_JobDetails]          
    @RequirementID = 104918          
---=======================================          
         
Modified By : Shailesh Desai- 09 May 2023          
Display the req on rangam site only when the IsDisplayOnRangamSite flag is checked true -- Request from Karl CAB-9252          
Modified By : Srishti Gaur- 22 Feb 2024          
Added statusId for Job alert listing - CABID:10222        
Modified By : Srishti Gaur- 29 May 2024        
Added ClientID For CABID:10436       
Changed History                  
 SrNo  Updated Date  Updated by   Desc                  
 1  28 Oct 2024  Srishti Gaur CABID:10895
 2  29 Oct 2024   Vaibhavi - 10895
*/          
@RequirementID INT = 0,          
@CandidateID   INT = NULL          
AS          
     BEGIN          
         BEGIN TRY          
             SET NOCOUNT ON;          
         
    DECLARE @ISSalaryVisibleConfig bit = 0;          
   /*First Check Citywise configuration*/          
   set @ISSalaryVisibleConfig  =          
   (          
    SELECT TOP 1 ISSalaryVisible  FROM REQUIREMENTMASTER RM WITH (NOLOCK)          
    INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.REQUIREMENTID=RM.REQUIREMENTID          
    INNER JOIN BETA_vw_AddressDetail RA WITH (NOLOCK) ON RA.ADDRESSID=RL.AddressID          
    INNER JOIN ClientLocationSalaryTxn CL  WITH (NOLOCK) ON CL.CityID = RA.CityID          
    AND RM.REQUIREMENTID=@RequirementID          
   )          
         
   /*Second Check State wise Configuration - When City wise configuration doesnt exists*/          
         
   IF @ISSalaryVisibleConfig IS NULL          
   BEGIN          
    set @ISSalaryVisibleConfig  =          
   (          
    SELECT TOP 1 ISSalaryVisible  FROM REQUIREMENTMASTER RM  with(nolock)          
    INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RL.REQUIREMENTID=RM.REQUIREMENTID          
    INNER JOIN BETA_vw_AddressDetail RA WITH (NOLOCK) ON RA.ADDRESSID=RL.AddressID          
    INNER JOIN ClientLocationSalaryTxn CL WITH (NOLOCK) ON CL.StateID = RA.StateID  and (CL.CityID is null or CL.CityID =0)          
    AND RM.REQUIREMENTID=@RequirementID          
   )          
   END;          
             
         
         
             SELECT RM.RequirementID,          
                    JTM.JobTitleText,          
                    CONCAT(Left(Requirementcode,Charindex('-',Requirementcode)), SUBSTRING(Right(Requirementcode,LEN(Requirementcode)-LEN(Left(Requirementcode,Charindex('-',Requirementcode)))), charindex('-',Right(Requirementcode,LEN(Requirementcode)-LEN(
  
    
     
       
         
         
         
         
         
         
         
    Left(Requirementcode,Charindex('-',Requirementcode)))))+1, LEN(Requirementcode))) AS RequirementCode,          
                    --CONCAT(ISNULL(VA.CityName+' ', ''), ISNULL(VA.StateName+' ', ''), ISNULL('('+VA.StateShortName+') ', ''), VA.ZIPCode) AS Location,          
     (CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )          
      then          
      (COALESCE(VA.CityName+', ', '')+COALESCE(VA.StateName+' ', '')+ISNULL(VA.ZIPCode, ''))        
      WHEN RM.IsRemoteLocation = 1 then ISNULL(CM.Code,'US') +'-Location Independent'          
      ELSE          
      COALESCE(VA.CityName+', ', '')+COALESCE(VA.StateShortName+' ', '')+ISNULL(VA.ZIPCode, '')          
      END)          
      as Location,          
      (CASE WHEN (RM.IsRemoteLocation = 1 AND RRW.IsStartRemoteDueToCovid = 1 )          
      then          
      (COALESCE(VA.CityName+', ', '')+COALESCE(VA.StateName+' ', ''))          
      WHEN RM.IsRemoteLocation = 1 then ISNULL(CM.Code,'US') +'-Location Independent'          
      ELSE          
      COALESCE(VA.CityName+', ', '')+COALESCE(VA.StateShortName+' ', '')          
     END)          
      as LocationForJobTitle,          
         
                    RM.RequirementDuration,          
                    --RM.RequirementJobDescription,     
                   RequirementJobDescription = (select dbo.UDF_Get_RemoveRemoteKeywords(RM.RequirementJobDescription)), --CABID:10895           
                    PostedDate = CASE          
                                     WHEN Rdate.CreatedDate IS NULL          
                                     THEN ''          
                                     ELSE CONVERT(   VARCHAR(12), Rdate.CreatedDate, 101)          
                                 END,          
     DatePostedGoogle=CONVERT(VARCHAR(33), Rdate.CreatedDate, 126) ,          
     CASE WHEN (RM.RequirementCloseTentativeDate IS NULL )          
     THEN          
     CONVERT(VARCHAR(33), DATEADD(DAY, 30,          
      Getdate()), 126)          
     ELSE          
     CONVERT(VARCHAR(33), RM.RequirementCloseTentativeDate, 126)          
     END AS ValidThroughGoogle,          
                    UM.DisplayUserName,          
                    UM.UserEmail,          
      Phone = '908-704-8843', --UM.CellPhone,          
                    UM.Extension,          
          UM.UserID,          
                    STXN.StatusName,          
                    RM.IsJobPostInZipRecruiter,          
                    VA.CityName,          
                    VA.StateName,          
     VA.RegionName,          
     VA.ZIPCode,          
     VA.CountryName,          
     VA.CountryShortName,          
     JTYM.JobTypeText AS EmploymentType,          
     VA.BaseAddress  as GoogleJobAddress,          
                    CASE          
                        WHEN EXISTS          
             (          
                 SELECT 1          
                 FROM [dbo].[CandidateRequirementActivityTxn] WITH (NOLOCK)          
                 WHERE CandidateID = @CandidateID          
                       AND RequirementID = @RequirementID          
                       AND JobActivityTypeID IN(2)          
             )          
                        THEN 1          
                        ELSE 0          
                    END AS RCISaved,          
             (          
                 SELECT SelectionID          
                 FROM Selection WITH (NOLOCK)          
                 WHERE RequirementID = @RequirementID          
                       AND CandidateID = @CandidateID          
             ) AS RCIApplied,          
                   --RSTXN.StatusID,          
       --CASE WHEN RSTXN.StatusID in (1,10,11,6) Then 1 ELSE RSTXN.StatusID END as StatusID ,/*Change by Kruti CAB 8781*/          
    CASE WHEN RSTXN.StatusID in (1,11,13) THen 1 ELSE RSTXN.StatusID END as StatusID ,          
                    CreatedDate = CASE          
                                      WHEN Rdate.CreatedDate IS NULL          
                    THEN ''          
                                      ELSE CONVERT(  VARCHAR(12), Rdate.CreatedDate, 101)          
                                  END,          
                    ModifiedDate = CASE          
                                       WHEN Rdate.ModifiedDate IS NULL          
                                       THEN ''          
                                       ELSE CONVERT( VARCHAR(12), Rdate.ModifiedDate, 101)          
                                   END          
           ,ISMinPayRateRange = CASE WHEN RR.MinPayRate IS NOT NULL OR RR.MinPayRate != 0 THEN 1 ELSE 0 END          
           ,ISMaxPayRateRange = CASE WHEN RR.MaxPayRate IS NOT NULL OR RR.MaxPayRate != 0 THEN 1 ELSE 0 END          
           --,MinPayRate = CM.CurrencySymbol +''+ CAST(RR.MinPayRate AS nvarchar(50)) + ' per ' + PTM.PayRateTypeText          
           ,RR.MinPayRate          
           --,MaxPayRate = CM.CurrencySymbol +''+  CAST(RR.MaxPayRate AS nvarchar(50)) + ' per '   + PTM.PayRateTypeText          
           ,RR.MaxPayRate          
           --,CMS.ISSalaryVisible          
           ,@ISSalaryVisibleConfig as ISSalaryVisible /*Added by Bhavesh - CAB 8775*/          
           ,PTM.PayRateTypeText          
           ,CM.CurrencySymbol          
           ,SEM.PageTitle          
           ,SEM.PageDescription          
           ,SEM.PageKeywords        
     ,CMS.ClientID  
     ,RM.IsRemoteLocation  
     ,RRW.IsStartRemoteDueToCovid       
             FROM RequirementMaster RM WITH (NOLOCK)          
                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID          
                  LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON rl.RequirementID = RM.RequirementID --Join Change Apeksha-1-April          
      LEFT JOIN BETA_vw_AddressDetail VA WITH (NOLOCK) ON VA.AddressID = RL.AddressID --Join Change Apeksha-1-April          
                  LEFT JOIN RequirementUserTxn RUTXN WITH (NOLOCK) ON RUTXN.RequirementID = RM.RequirementID          
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID =ISNULL(RUTXN.TeamLead,RUTXN.SDMID)          
                  LEFT JOIN RequirementDates Rdate WITH (NOLOCK) ON Rdate.RequirementID = RM.RequirementID          
                  LEFT JOIN RequirementStatusTxn RSTXN WITH (NOLOCK) ON RSTXN.RequirementID = RM.RequirementID          
                  LEFT JOIN StatusMaster STXN WITH (NOLOCK) ON RSTXN.StatusID = STXN.StatusID          
      LEFT JOIN JOBTYPEMASTER JTYM WITH (NOLOCK) ON JTYM.JobTypeID=RM.JobTypeID          
      LEFT JOIN [RequirementRemoteWork] RRW WITH (NOLOCK) ON RM.RequirementID=RRW.RequirementID  AND (RRW.IsStartRemoteDueToCovid = 0 OR RRW.IsStartRemoteDueToCovid IS NULL)            -- removed temp Remote location jobs        
      LEFT JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID          
      LEFT JOIN CurrencyMaster CM WITH(NOLOCK) ON CM.CountryID = RM.CountryID          
      LEFT JOIN PayRateTypeMaster PTM WITH(NOLOCK) ON PTM.PayRateTypeID = RR.PayRateTypeID          
      LEFT JOIN CLIENTMASTER CMS WITH(NOLOCK) ON RM.CLIENTID=CMS.CLIENTID          
      LEFT JOIN SEOConfigurationMaster SEM WITH(NOLOCK) ON RM.RequirementID = SEM.RequirementID --added by kruti for seo configuration          
               
             WHERE rm.RequirementID = @RequirementID          
    AND IsDisplayOnRangamSite=1  -- added by Shailesh Desai to display the req on rangam site only when the flag is checked true          
	AND (RM.IsRemoteLocation = 0 OR RM.IsRemoteLocation IS NULL); -- removed Remote location jobs
         END TRY          
         BEGIN CATCH          
             EXEC uspErrorHandling;          
         END CATCH;          
     END;

GO

