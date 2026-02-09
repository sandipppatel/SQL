    
CREATE PROCEDURE [dbo].[Beta_usp_Get_Submission]                            
 /*                            
Author  : Haresh Kyada                            
Created ON. : 11/15/2018                            
Parameter : exec [Beta_usp_Get_Submission] 1,10952014,123602,1081                            
     --Will provide you param soon                               
*/                      
--=====================================================                      
--S.NO  DATE    NAME   DESCRIPTION                      
--1   28/01/2025   Srishti Gaur  CABID:10796 added a property IsDirectorValidation          
--2   25/02/2025 Srishti Gaur Added a column CurrentStage in select      
--2.    26-march-2025      chaitali shinde        left join of CurrencyMaster,Added CurrencySymbol in Select     
--=====================================================                      
                  
@CompanyID TINYINT                        
,@SelectionID INT                          
,@SubmissionID INT                       
,@UserID INT                          
                            
AS                            
BEGIN                            
 BEGIN TRY                            
  SET NOCOUNT ON                            
  DECLARE @Status BIT=NULL                            
  DECLARE @SubID INT                            
                              
  DECLARE @CandidateID INT = 0                            
  DECLARE @RequirementID INT = 0                            
                              
  DECLARE @CurrentStatus INT= 1                            
                            
  DECLARE @IsParsedByRchilli INT=0                            
                            
                            
  SELECT @CandidateID = CandidateID                            
    ,@RequirementID = RequirementID                            
   FROM Selection WITH (NOLOCK)                            
   WHERE SelectionID = @SelectionID                            
                            
                            
                              
  SELECT @SubID = ISNULL(stxn.SubmissionID,0)                            
  ,@Status=CASE WHEN STXN.SubmissionID IS NULL THEN 1 ELSE 0 END                            
  FROM Selection S WITH (NOLOCK)                            
   INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID                            
   INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID                            
   INNER JOIN SubmissionTXN STXN WITH (NOLOCK) ON STXN.MultipleSelectionID = Ms.MultipleSelectionID                               
  WHERE S.SelectionID = @SelectionID AND S.CompanyID=@CompanyID                            
                              
                              
  IF @SubID IS NULL                            
   BEGIN                            
    SET @SubmissionID=0                            
   END                            
  IF @Status IS NULL                            
   BEGIN                            
    SET @Status=1                            
   END                            
                              
    SET @IsParsedByRchilli =(SELECT Count(RchilliDetailsMasterID) FROM RchilliDetailsMaster WITH(NOLOCK)                             
    WHERE SelectionID=@SelectionID)                            
  -- Need to include Submission Resume also if needed                             
  IF (@SubID<>0 AND @Status=0)                            
   BEGIN                             
                        
    SELECT @CurrentStatus=SubmissionStatus                             
    FROM SubmissionMaster WITH(NOLOCK) WHERE SubmissionID=@SubmissionID AND CompanyID=@CompanyID                    
 ;WITH RankedSRNTs AS (              
    SELECT               
        SRNT.SelectionID,              
        SRNT.BillRateFromClient,                 
        SRNT.PayRateToCandidate,                
        SRNT.IsDirectorValidation,                  
        SRNT.IsDSDValidation,              
        ROW_NUMBER() OVER (PARTITION BY SRNT.SelectionID ORDER BY SRNT.NotificationId DESC) AS RowNum              
    FROM SendRateUpdateEmailNotificationTxn SRNT              
    WHERE SRNT.SelectionID = @SelectionID              
)                        
    SELECT SM.SubmissionID ,                  
 COALESCE(RankedSRNTs.BillRateFromClient, SM.BillRateFromClient) AS BillRateFromClient,                  
 COALESCE(RankedSRNTs.PayRateToCandidate, SM.PayRateToCandidate) AS PayRateToCandidate,                  
     --,SM.BillRateFromClient                         
     --,SM.PayRateToCandidate                            
     SM.PayRateTypeID                            
     ,SubmissionPayRateText=SubPTM.PayRateTypeText                            
     ,SubmissionStatus=CASE WHEN SM.SubmissionStatus=2 THEN 7 ELSE  ISNULL(INS.ResumeStatus,4) END                            
     ,[Availability] =SM.[Availability]                            
     ,PM.ProspectiveDistanceInMiles                            
     ,SM.ResumeID                            
     ,SM.FederalID                            
     ,SM.IsReadyForBackgroundCheck                            
     ,SM.IsReadyForDrugTest                       
     ,SC.SubmissionComment                            
     ,SCA.AccountManagerComment                            
     ,SU.UserId                            
     ,SU.SubmissionDate                            
     ,SU.IsSubmitted                            
     ,S.RequirementID                            
     ,S.CandidateID                            
     ,S.SelectionID                                 
     ,CFLAG.IsReadyFor401k                            
     ,CFLAG.IsVeterans                            
     --,IsReadyToSubmitNotification = 1                            
                                 
     ,CD.FirstName                             
     ,CD.LastName                             
     ,CD.MiddleName                             
     ,CD.Prefix                             
     ,CD.SSN                             
     ,CD.Email                             
     ,CD.Home                             
     ,CD.Mobile                             
     ,CD.Work                             
     ,CD.WorkExt                             
     ,CD.Fax                             
     ,CD.AdditionalInfo                            
     ,CD.Birthdate                             
     ,CD.HRBirthdate                             
     ,CD.ProfileUpdated                            
     ,CD.PortalNameID                             
     ,CD.PortalNameText                             
     ,CD.PortalID                            
     ,CD.Address1                             
     ,CD.Address2                             
     ,CD.CityName                             
     ,CD.StateShortName                             
  ,CD.StateName                             
     ,CD.MainAddress                             
     ,CD.FullAddress                             
     ,CD.ZIPCode                             
     ,CD.AddressID                             
     ,CD.Latitude                            
     ,CD.Longitude                             
     ,CD.MaxSalary                             
     ,CD.MinSalary                                  
     ,CD.SalaryID                             
     ,CD.PayRateTypeText                             
     ,CD.CandidateVisaID                             
     ,CD.VisaExpiryDate                             
     ,CD.VisaID                             
     ,CD.VisaName                             
     ,CD.VisaNote                             
     ,CD.JobtypeTxn                            
     ,CD.TotalYears                        
  ,RankedSRNTs.IsDirectorValidation                        
     ,RankedSRNTs.IsDSDValidation              
  ,SS.ActionID as CurrentStage             
     ,RelocationCity=(SELECT STUFF((SELECT ','+cities.CityName+ISNULL('('+csm.StateShortName+')','')                             
      FROM CandidateRelocation crec WITH (NOLOCK)                            
      LEFT OUTER JOIN CityMaster cities WITH (NOLOCK)                             
       ON cities.CityID=crec.CityID                            
      LEFT OUTER JOIN StateMaster csm WITH (NOLOCK)                             
       ON csm.StateID=cities.StateID                            
      WHERE crec.CandidateID=CD.CandidateID                            
      FOR XML PATH('')),1,1,''))                            
     ,RelocationState=(SELECT STUFF((SELECT ','+csm.StateName                            
      FROM CandidateRelocation crec WITH (NOLOCK)                            
      INNER JOIN StateMaster csm WITH (NOLOCK)                             
       ON csm.StateID=crec.StateID                            
      WHERE crec.CandidateID=CD.CandidateID AND crec.CityID IS  NULL                            
      FOR XML PATH('')),1,1,''))                             
                                  
                                  
     ,RM.RequirementCode                          
     ,ReqBaseAddress=RAD.BaseAddress                            
     ,JTM.JobTitleText                            
     ,client.ClientName                            
     ,client.ClientID                            
     ,RM.RequirementDuration                            
     ,rm.RequirementOpenDate                            
     ,ReqBillRateFromClient =ISNULL(CONVERT(VARCHAR,RRRate.BillRateFromClient),'') +'/'+ RRPTM.PayRateTypeText                            
     ,rm.RequirementJobDescription                            
     ,rm.PositionsOpened                            
     ,rm.Slots                            
                            
     --submisison review details                            
     ,scd.SubmissionConfirmedDetailID                            
     ,scd.JoiningTimeText                            
     ,scd.IsConfirmationReceived                            
     ,scd.ConfRcvDetail                            
     ,scd.IsReferenceReceived                            
     ,scd.RefRcvDetail                            
     ,scd.Nationality                            
     ,scd.IsCrimeAdmitted                            
     ,scd.CrimeDetail                            
     ,scd.ReasonForChange                            
     ,scd.IsSubmittedIn3MonthsForClient                 
     ,scd.SubmissionDetail                            
     ,scd.IsGraduate                            
     ,scd.EducationDetail                            
     ,scd.CanProvideEducationProof                            
     ,scd.AnyOtherInterviewOrJobOffer                            
                            
     ,Transportation=CASE WHEN scd.SelectionID IS NULL THEN                             
      CASE WHEN RAD.Longitude IS NOT NULL THEN                           
        ltrim(rtrim(str(Round((GEOGRAPHY::Point(isnull(rad.Latitude,0), isnull(rad.Longitude,0), 4326)                            
       .STDistance(GEOGRAPHY::Point(ISNULL(Cd.Latitude,0),ISNULL(CD.Longitude,0), 4326)))/ 1609.344,2) )))                            
       ELSE                             
        ''                            
       END                            
     ELSE                             
       scd.Transportation                      
     END                            
     ,scd.DeviceConfirmation                            
     ,scd.DressCode                            
     ,scd.ManufacturingEnvironment                            
     ,scd.Attendance                            
     ,scd.Keypoints                            
     ,RM.JobTypeID as JobTypeID                            
     ,IsResumeTemplateExists=(SELECT COUNT(ClientResumeTemplateID) FROM ClientResumeTemplateDocument WITH(NOLOCK) WHERE ClientID=RM.ClientID AND IsActive=1)                            
     ,CAST(CPED.Certification  as varchar(max))as Certification                            
                            
     ,IsParsedByRchilli=@IsParsedByRchilli                            
     ,ISNULL(CRDT.RchilliDetailsText,'') as Training                            
     ,CD.ExperiencesID                            
     ,CD.CountryID                            
     ,CountryShortName= lower(CNM.CountryShortName)                            
     ,CGT.GenderID                            
     ,CET.EthnicityID                            
     ,CRT.HumanRaceID                            
     ,CDT.DisabilityID                            
     ,CVT.VeteranServeID        
     ,ISNULL(Cur.CurrencySymbol,'$') AS CurrencySymbol     
     ,CD.AdditionalEmails    
    FROM [dbo].SubmissionMaster SM WITH (NOLOCK)                            
    LEFT JOIN PayRateTypeMaster  SubPTM WITH (NOLOCK) ON SubPTM.PayRateTypeID= SM.PayRateTypeID                            
    INNER JOIN SubmissionTXN sTxn WITH (NOLOCK) ON sTxn.SubmissionID = Sm.SubmissionID                            
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = sTxn.MultipleSelectionID                            
    INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID                            
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID                            
    LEFT OUTER JOIN SubmissionComment SC WITH (NOLOCK) ON SC.SubmissionID = SM.SubmissionID                            
    LEFT OUTER JOIN SubmissionAccountManagerComment SCA WITH (NOLOCK) ON SCA.SubmissionID = SM.SubmissionID                            
    LEFT OUTER JOIN SubmissionByUser SU WITH (NOLOCK) ON SU.SubmissionID = SM.SubmissionID                            
                                
    LEFT JOIN MultipleSelection msDis WITH (NOLOCK) ON msDis.SelectionID = s.SelectionID                            
     AND msDis.ActionTaken=2                            
    LEFT JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID = msDis.MultipleSelectionID                            
    LEFT  JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = pTxn.ProspectiveID                            
                                
                            
    LEFT JOIN  Beta_vw_Candidate_Flags  CFLAG WITH (NOLOCK) ON CFLAG.CandidateID = S.CandidateID                            
    INNER JOIN Beta_vw_Candidate_All_Detail CD WITH (NOLOCK)                            
     ON CD.CandidateID=S.CandidateID                            
    LEFT JOIN CandidateRchilliDetailsTxn CRDT WITH(NOLOCK) ON CD.CandidateID=CRDT.CandidateID                            
    AND CRDT.RchilliDetailsTypeID=18                            
                 
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID= S.RequirementID                            
    INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID= RM.ClientID                            
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID= RM.JobTitleID                            
    LEFT JOIN RequirementRate RRRate WITH (NOLOCK) ON RRRate.RequirementID= RM.RequirementID                            
    LEFT JOIN PayRateTypeMaster  RRPTM WITH (NOLOCK) ON RRPTM.PayRateTypeID= RRRate.PayRateTypeID                            
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID= RM.RequirementID                            
    LEFT JOIN Beta_vw_AddressDetail RAD WITH (NOLOCK) ON RAD.AddressID= RL.AddressID                            
    LEFT JOIN RequirementDates RDates WITH (NOLOCK) ON RDates.RequirementID= RM.RequirementID                            
    LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID                            
                                
    LEFT JOIN CandidateProfessionalExperienceDetails CPED WITH(NOLOCK) ON CPED.ExperiencesID=CD.ExperiencesID                            
    --submission review details table                            
    LEFT JOIN SubmissionConfirmedDetail scd WITH(NOLOCK) ON scd.SelectionID=S.SelectionID                            
    LEFT JOIN(                            
     SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID                             
      FROM IntensityDetailSelection WITH (NOLOCK)                             
      GROUP BY SelectionID                            
     ) as Reviews on Reviews.SelectionID=S.SelectionID                            
     LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)                             
      ON ins.IntensityDetailID=Reviews.IntensityDetailID                            
     LEFT JOIN CountryMaster CNM WITH (NOLOCK) ON  CNM.CountryID=CD.CountryID                            
                            
    --Added By Shailesh Desai On 19 May 2023                            
    LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID                         
    LEFT JOIN RankedSRNTs ON RankedSRNTs.SelectionID = S.SelectionID AND RankedSRNTs.RowNum = 1      
 LEFT JOIN CurrencyMaster Cur WITH(NOLOCK) ON RM.CountryID = Cur.CountryID  AND Cur.IsActive = 1      
    WHERE s.SelectionID = @SelectionID                            
    AND S.CandidateID=@CandidateID                            
   END                            
  ELSE IF (@SelectionID <> 0)                            
   BEGIN                  
   ;WITH RankedSRNTs AS (              
    SELECT               
        SRNT.SelectionID,              
        SRNT.BillRateFromClient,                 
        SRNT.PayRateToCandidate,                
        SRNT.IsDirectorValidation,                  
        SRNT.IsDSDValidation,              
        ROW_NUMBER() OVER (PARTITION BY SRNT.SelectionID ORDER BY SRNT.NotificationId DESC) AS RowNum              
    FROM SendRateUpdateEmailNotificationTxn SRNT              
    WHERE SRNT.SelectionID = @SelectionID              
)                 
   SELECT                   
    COALESCE(RankedSRNTs.BillRateFromClient, RRRate.BillRateFromClient) AS BillRateFromClient,              
 COALESCE(RankedSRNTs.PayRateToCandidate, RRRate.PayRateToCandidate) AS PayRateToCandidate,                  
 --  RRRate.BillRateFromClient                          
 --,RRRate.PayRateToCandidate                        
     --,PayRateToCandidate = PM.Amount                            
     PayRateTypeID = PM.PayRateID                            
     ,SubmissionPayRateText=ProPTM.PayRateTypeText                            
     ,[Availability] =pm.Availability                            
     ,ProspectiveDistanceInMiles                            
     ,S.RequirementID                            
     ,S.CandidateID                            
     ,S.SelectionID                            
     ,SCD.SubmissionConfirmedDetailID                            
     ,CFLAG.IsReadyFor401k                            
     ,CFLAG.IsVeterans                            
     ,SubmissionStatus=ISNULL(INS.ResumeStatus,4)-- DEFAULT PENDING FOR CHECK OPEN SLOT OVER                            
     --,IsReadyToSubmitNotification = 0                                 
     ,CD.FirstName                             
     ,CD.LastName                             
     ,CD.MiddleName                             
     ,CD.Prefix                             
     ,CD.SSN                             
     ,CD.Email                             
     ,CD.Home                             
     ,CD.Mobile                             
     ,CD.Work                             
     ,CD.WorkExt                             
     ,CD.Fax                             
     ,CD.AdditionalInfo                                 ,CD.Birthdate                             
     ,CD.HRBirthdate                             
     ,CD.ProfileUpdated                            
     ,CD.PortalNameID                             
     ,CD.PortalNameText                             
     ,CD.PortalID                            
     ,CD.Address1                             
     ,CD.Address2                             
     ,CD.CityName                             
     ,CD.StateShortName                             
     ,CD.StateName                             
     ,CD.MainAddress                             
     ,CD.FullAddress                             
     ,CD.ZIPCode                             
     ,CD.AddressID                
     ,CD.Latitude                            
     ,CD.Longitude                    
     ,CD.MaxSalary                             
     ,CD.MinSalary                                  
     ,CD.SalaryID                             
     ,CD.PayRateTypeText                             
     ,CD.CandidateVisaID                             
     ,CD.VisaExpiryDate                             
     ,CD.VisaID                             
     ,CD.VisaName                             
     ,CD.VisaNote                             
     ,CD.JobtypeTxn                             
     ,CD.TotalYears                            
     ,CD.Relocation                            
     ,RelocationCity=(SELECT STUFF((SELECT ','+cities.CityName+ISNULL('('+csm.StateShortName+')','')                          
      FROM CandidateRelocation crec WITH (NOLOCK)                            
      LEFT OUTER JOIN CityMaster cities WITH (NOLOCK)                          
 ON cities.CityID=crec.CityID                            
      LEFT OUTER JOIN StateMaster csm WITH (NOLOCK)                             
       ON csm.StateID=cities.StateID                            
      WHERE crec.CandidateID=CD.CandidateID                            
      FOR XML PATH('')),1,1,''))                            
     ,RelocationState=(SELECT STUFF((SELECT ','+csm.StateName                            
      FROM CandidateRelocation crec WITH (NOLOCK)                            
      INNER JOIN StateMaster csm WITH (NOLOCK)                             
       ON csm.StateID=crec.StateID                            
      WHERE crec.CandidateID=CD.CandidateID AND crec.CityID IS  NULL                          
      FOR XML PATH('')),1,1,''))                            
                                 
     ,RM.RequirementCode                            
     ,ReqBaseAddress=RAD.BaseAddress                            
     ,JTM.JobTitleText                            
     ,client.ClientName                            
     ,client.ClientID                            
     ,RM.RequirementDuration                            
     ,rm.RequirementOpenDate                            
     ,ReqBillRateFromClient =ISNULL(CONVERT(VARCHAR,RRRate.BillRateFromClient),'') +'/'+ RRPTM.PayRateTypeText                            
     ,rm.RequirementJobDescription                            
     ,rm.PositionsOpened                            
     ,rm.Slots                            
                            
     --submisison review details                            
     ,scd.SubmissionConfirmedDetailID                            
     ,scd.JoiningTimeText                            
     ,scd.IsConfirmationReceived                            
     ,scd.ConfRcvDetail                            
     ,scd.IsReferenceReceived                            
     ,scd.RefRcvDetail                            
     ,scd.Nationality                            
     ,scd.IsCrimeAdmitted                            
     ,scd.CrimeDetail                            
     ,scd.ReasonForChange                            
     ,scd.IsSubmittedIn3MonthsForClient                            
     ,scd.SubmissionDetail                            
     ,scd.IsGraduate                            
     ,scd.EducationDetail                            
    ,scd.CanProvideEducationProof                            
     ,scd.AnyOtherInterviewOrJobOffer                            
                            
     ,Transportation=CASE WHEN scd.SelectionID IS NULL THEN                             
      CASE WHEN RAD.Longitude IS NOT NULL THEN                             
        ltrim(rtrim(str(Round((GEOGRAPHY::Point(isnull(rad.Latitude,0), isnull(rad.Longitude,0), 4326)                            
       .STDistance(GEOGRAPHY::Point(ISNULL(Cd.Latitude,0),ISNULL(CD.Longitude,0), 4326)))/ 1609.344,2) )))                            
       ELSE                             
        ''                            
       END                            
     ELSE                             
       scd.Transportation                            
     END                            
     ,scd.DeviceConfirmation                            
     ,scd.DressCode                            
     ,scd.ManufacturingEnvironment                            
     ,scd.Attendance                            
     ,scd.Keypoints                            
     ,RM.JobTypeID as JobTypeID                            
     ,IsResumeTemplateExists=(SELECT COUNT(ClientResumeTemplateID) FROM ClientResumeTemplateDocument WITH(NOLOCK) WHERE ClientID=RM.ClientID AND IsActive=1)                            
     ,IsParsedByRchilli=@IsParsedByRchilli                            
   ,ISNULL(CRDT.RchilliDetailsTypeID,'') As Training                            
     ,CD.ExperiencesID                            
     ,CD.CountryID                            
     ,CountryShortName= lower(CNM.CountryShortName)                            
     ,CGT.GenderID                            
     ,CET.EthnicityID                            
     ,CRT.HumanRaceID                            
     ,CDT.DisabilityID                            
     ,CVT.VeteranServeID                          
  ,RankedSRNTs.IsDirectorValidation               
  ,RankedSRNTs.IsDSDValidation             
  ,SS.ActionID as CurrentStage    
   ,ISNULL(Cur.CurrencySymbol,'$') AS CurrencySymbol   
   ,CD.AdditionalEmails   
    FROM [dbo].Selection S WITH (NOLOCK)                            
    INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID                            
    INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID                            
    LEFT JOIN [dbo].SubmissionConfirmedDetail SCD WITH (NOLOCK) ON SCD.SelectionID = S.SelectionID                            
    INNER JOIN ProspectiveTXN pTxn WITH (NOLOCK) ON pTxn.MultipleSelectionID = MS.MultipleSelectionID                            
    INNER JOIN ProspectiveMaster PM WITH (NOLOCK) ON PM.ProspectiveID = pTxn.ProspectiveID                            
    LEFT JOIN PayRateTypeMaster  ProPTM WITH (NOLOCK) ON ProPTM.PayRateTypeID= PM.PayRateID                            
    LEFT JOIN  Beta_vw_Candidate_Flags  CFLAG ON CFLAG.CandidateID = S.CandidateID                            
    INNER JOIN Beta_vw_Candidate_All_Detail CD WITH (NOLOCK) ON CD.CandidateID=S.CandidateID                            
    LEFT JOIN CandidateRchilliDetailsTxn CRDT WITH(NOLOCK) ON CD.CandidateID = CRDT.CandidateID                            
    AND CRDT.RchilliDetailsTypeID=18                            
                                
    INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID= S.RequirementID                            
    INNER JOIN ClientMaster client WITH (NOLOCK) ON client.ClientID= RM.ClientID                            
    INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID= RM.JobTitleID                            
    LEFT JOIN RequirementRate RRRate WITH (NOLOCK) ON RRRate.RequirementID= RM.RequirementID           
    LEFT JOIN PayRateTypeMaster  RRPTM WITH (NOLOCK) ON RRPTM.PayRateTypeID= RRRate.PayRateTypeID                            
    LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID= RM.RequirementID        
    LEFT JOIN Beta_vw_AddressDetail RAD WITH (NOLOCK) ON RAD.AddressID= RL.AddressID                            
    LEFT JOIN RequirementDates RDates WITH (NOLOCK) ON RDates.RequirementID= RM.RequirementID                            
                                
    LEFT JOIN CandidateProfessionalExperienceDetails CPED WITH(NOLOCK) ON CPED.ExperiencesID=CD.ExperiencesID                            
    --submission review details table                            
    LEFT JOIN(                            
     SELECT SelectionID,max(IntensityDetailID) AS IntensityDetailID                             
      FROM IntensityDetailSelection WITH (NOLOCK)                             
      GROUP BY SelectionID                            
     ) as Reviews on Reviews.SelectionID=S.SelectionID                            
     LEFT JOIN IntensityDetailSelection INS WITH (NOLOCK)                             
      ON ins.IntensityDetailID=Reviews.IntensityDetailID                            
      LEFT JOIN JobTypeMaster JT WITH(NOLOCK) ON RM.JobTypeID=JT.JobTypeID                             
      LEFT JOIN CountryMaster CNM WITH (NOLOCK) ON   CNM.CountryID=CD.CountryID                            
     --Added By Shailesh Desai On 19 May 2023                            
    LEFT JOIN CandidateGenderTxn CGT WITH(NOLOCK) ON CGT.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateEthnicityTxn CET WITH(NOLOCK) ON CET.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateRaceTxn CRT WITH(NOLOCK) ON CRT.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateDisabilityTxn CDT WITH(NOLOCK) ON CDT.CandidateID = S.CandidateID                            
    LEFT JOIN CandidateVeteranServeTxn CVT WITH(NOLOCK) ON CVT.CandidateID = S.CandidateID                         
    LEFT JOIN RankedSRNTs ON RankedSRNTs.SelectionID = S.SelectionID AND RankedSRNTs.RowNum = 1      
 LEFT JOIN CurrencyMaster Cur WITH(NOLOCK) ON RM.CountryID = Cur.CountryID  AND Cur.IsActive = 1      
    
 WHERE S.SelectionID = @SelectionID                             
    AND S.CandidateID=@CandidateID                            
                            
   END                            
                            
  SELECT SR.ResumeID                            
  ,CandidateID                            
  ,[FileName]                            
  ,FileExtension                            
  ,FileType                            
  ,CreatedDate=FORMAT(SR.CreatedDate,'MM/dd/yyyy hh:mm:ss')                            
  ,um.DisplayUserName                             
  ,SubmissionResumeTxnID                            
  ,SubmissionStatus=CASE WHEN @SubID>0 THEN 1 ELSE 0 END                            
  FROM SubmissionResume SR WITH (NOLOCK)                            
  LEFT JOIN UserMaster UM WITH (NOLOCK)                            
   ON UM.UserID=SR.CreatedBy                            
  LEFT JOIN SubmissionResumeTxn SRT WITH(NOLOCK)                            
   ON SRT.ResumeID=SR.ResumeID                            
  WHERE CandidateID=@CandidateID AND SR.CompanyID=@CompanyID                          
  ORDER BY SR.CreatedDate DESC --Drashti Patel on Auguest 2nd 2024 - Request by Ankit                       
                             
                              
 -- Review Details                            
  EXEC Beta_usp_GetAll_IntensityDetailSelection @SelectionID,@CompanyID                            
                            
  EXEC Beta_usp_GetAll_Candidate_Reference @CompanyID,@CandidateID                            
                            
  EXEC Beta_usp_Phone_Communication_By_SelectionID  @SelectionID,@CompanyID                            
                            
                                    
        SELECT  SRNT1.SenderID,                         
                                SRNT1.SelectionID,                         
                                SRNT1.SubmissionStatus,         
                                SRNT1.CommentbyDirector,                      
        CASE      WHEN SRNT1.SubmissionStatus = 1 THEN 'Accept'                            
            WHEN SRNT1.SubmissionStatus = 2 THEN 'On Hold'                            
      WHEN SRNT1.SubmissionStatus = 3 THEN 'Reject'                            
           WHEN SRNT1.SubmissionStatus = 5 THEN 'Under Review'                            
            WHEN SRNT1.SubmissionStatus = 6 THEN 'Ready for Submission'                           
            WHEN SRNT1.SubmissionStatus = 7 THEN 'Submitted'                       
            ELSE 'Pending Action'     END AS SubmissionStatusName                      
                FROM SendRateUpdateEmailNotificationTxn SRNT1 WITH (NOLOCK)                        
                WHERE SRNT1.SubmissionStatus IS NOT NULL                         
                AND SRNT1.CommentbyDirector IS NOT NULL                      
     AND SELECTIONID = @SelectionID                       
     Order by SRNT1.NotificationID DESC                      
                                  
                      
  SET NOCOUNT OFF                            
 END TRY                            
                            
 BEGIN CATCH                            
  EXEC uspErrorHandling                            
 END CATCH;                            
END

GO

