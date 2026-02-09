CREATE PROCEDURE [dbo].[Usp_SC_JobSeeker_Get_JobRequirementDetails]     
-- =============================================            
-- Author:  Vishakha Thorave            
-- Create date: 6 June 2022            
-- Description: Get Job Requirements            
-- EXEC Usp_SC_JobSeeker_Get_JobRequirementDetails 45408,13,3            
      
-- Revised History:            
--  Name : Aravindhan            
-- Date : 03 Jul 2023            
-- DESC : TallentChannelID is included            
--Update History            
-------------------------------------------------------------------------------            
--Sr.No      Updated date    Updated By   Description             
-- 1.        20 Oct 2022    Sunil Patel  Added CountryShortName and BaseAddress            
-- 2.        21 Apr 2023    Aravindhan      PayRateToCandidateCurrencyID added And IsjobSaved            
-- 3.        27 Apr 2023    Aravindhan      TimeZone added under requirementShiftTiming            
-- 4.        28 Jun 2023    Aravindhan      Location formulation changes            
-- 5.        03 Jul 2023    Aravindhan      TallentChannelID is included            
-- 6.        19 Dec 2023    Toseef          Return AM contacts            
-- 7.        01 Jan 2024    Toseef   Return @ShareURL             
-- 8.  11 Feb 2025  Suchit   Posted date added         
-- 9.  03 Jun 2025  Ravisha   Added salary range related details         
-- =============================================            
-- Add the parameters for the stored procedure here   
-- EXEC [dbo].[Usp_SC_JobSeeker_Get_JobRequirementDetails]  129571,13,3,   2789910  
@RequirementID INT = 0      
, @ClientID INT = 0      
, @CandidateID INT = 0      
, @TalentChannelID INT = 0      
AS      
BEGIN      
 SET NOCOUNT ON;      
 BEGIN TRY      
  DECLARE @OnetID INT      
  SELECT      
   @OnetID = KeyValue      
  FROM Appconfig      
  WHERE KeyText = 'JobType.Onet.Recommendation'      
      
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
  
  DECLARE @IsJobSaved BIT = 0      
  IF EXISTS (SELECT      
     1      
    FROM CandidateRequirementActivityTxn WITH (NOLOCK)      
    WHERE RequirementID = @RequirementID      
    AND JobActivityTypeID = 2      
    AND CandidateID = @CandidateID)      
      
   SET @IsJobSaved = 1      
      
  ELSE      
      
   SET @IsJobSaved = 0      
      
  SELECT      
   rm.RequirementID      
     ,rm.PositionsOpened      
     ,rm.Slots      
     ,rm.CreatedDate      
     ,(SELECT      
     RequirementCode_Display      
    FROM UDF_SC_GetRangamJobReqNo(@ClientID, @RequirementID))      
   RequirementCode      
     ,rm.RequirementOpenDate      
     ,rm.RequirementCloseTentativeDate      
     ,rm.DueDate      
     ,DATEDIFF(DAY, rm.CreatedDate, GETDATE()) AS NoOfDays      
     ,rm.RequirementDuration      
     ,rm.RequirementJobDescription      
     ,CONVERT(VARCHAR, rm.CreatedDate, 107) AS CreatedDate      
     ,LTRIM(RIGHT(CONVERT(VARCHAR(20), rm.CreatedDate, 100), 7)) Createdtime      
     ,CreatedBy = CreateUser.DisplayUserName      
     ,ModifiedBy = ModifiedUser.DisplayUserName      
     ,CONVERT(VARCHAR, rm.ModifiedDate, 107) AS ModifiedDate      
     ,LTRIM(RIGHT(CONVERT(VARCHAR(20), rm.ModifiedDate, 100), 7)) Modifiedtime      
     ,JT.JobTitleText      
     ,Location = COALESCE(CITYM.CityName + ', ', '') + COALESCE(STM.StateShortName + ' ', '') + ISNULL(ZM.ZIPCode, '')      
     ,JTM.JobTypeText      
     ,'SourcePros' Source      
     ,RR.BillRateFromClient      
     ,RR.PayRateToCandidate      
     ,PRT.PayRateTypeText      
     ,LAI = CONVERT(INT, RI.TAI)      
     ,PAI = CONVERT(INT, RI.AAI)      
     ,Experience      
     ,ROT.DisplayCaption RemoteOptionType      
,SM.StatusName      
     ,ZM.ZIPCode      
     ,CITYM.CityName      
     ,STM.StateName      
     ,STM.StateShortName      
     ,rm.ClientID      
     ,CM.ClientName      
     ,RQS.Skills      
     ,vw_Add.CountryShortName      
     ,vw_Add.BaseAddress      
     ,DM.DepartmentName      
     ,(SELECT      
     S.SelectionDate      
    FROM selection S      
    WHERE S.Candidateid = @CandidateID      
    AND S.RequirementID = @RequirementID)      
   AS AppliedDate      
     ,CASE      
    WHEN A.actionId IN (5) THEN 'Interview'      
    WHEN A.actionId IN (8) THEN 'Not Selected'      
    WHEN A.actionId IN (1, 2) THEN 'Applied'      
    WHEN A.actionId IN (6, 7) THEN 'Hired'      
    WHEN A.actionId IN (3, 4) THEN 'In Review'      
    ELSE 'NA'      
   END ApplicationStatus      
     ,COALESCE((SELECT TOP 1      
     JobActivityDate      
    FROM CandidateRequirementActivityTxn WITH (NOLOCK)      
    WHERE RequirementID = @RequirementID      
    AND JobActivityTypeID = 4      
    AND CandidateID = @CandidateID)      
   , NULL) LastViewdDate      
     ,S.SelectionID      
     ,@IsJobSaved AS IsJobSaved      
     ,CU.Code PayRateToCandidateCurrencyCode      
     ,COALESCE(CT.CandidateRequirementActivityTxnID, 0) AS CandidateRequirementActivityTxnID      
     ,TalentChannelId = 3      
     ,ShareUrl = (SELECT      
     URLName      
    FROM dbo.WebsiteURL WITH (NOLOCK)      
    WHERE URLID = 11)      
   + 'rid=' + LTRIM(STR(rm.RequirementID)) + '&tid=3&cid=' + LTRIM(STR(rm.ClientID))      
     ,PostedDate =      
   CASE      
    WHEN Rdate.CreatedDate IS NULL THEN ''      
    ELSE CONVERT(VARCHAR(12), Rdate.CreatedDate, 101)      
   END      
     ,DatePostedGoogle = CONVERT(VARCHAR(33), Rdate.CreatedDate, 126)      
     ,CASE      
    WHEN (rm.RequirementCloseTentativeDate IS NULL) THEN CONVERT(VARCHAR(33), DATEADD(DAY, 30,      
     GETDATE()), 126)      
    ELSE CONVERT(VARCHAR(33), rm.RequirementCloseTentativeDate, 126)      
   END AS ValidThroughGoogle      
     ,RG.RegionName AS RegionName      
     ,CASE      
    WHEN Onet.JobActivityTypeID = @OnetID and (Onet.IsActive = 1 or Onet.IsActive IS NULL) THEN 1      
    ELSE 0      
   END IsOnet      
     ,COM.CountryShortName      
     ,STM.StateShortName      
     ,CITYM.CityName      
   ,ISMinPayRateRange = CASE WHEN RR.MinPayRate IS NOT NULL OR RR.MinPayRate != 0 THEN 1 ELSE 0 END                
    ,ISMaxPayRateRange = CASE WHEN RR.MaxPayRate IS NOT NULL OR RR.MaxPayRate != 0 THEN 1 ELSE 0 END                        
    ,RR.MinPayRate                           
    ,RR.MaxPayRate                        
    ,@ISSalaryVisibleConfig as ISSalaryVisible              
    ,PTM.PayRateTypeText                
    ,CurrM.CurrencySymbol                
  FROM RequirementMaster rm WITH (NOLOCK)      
  LEFT JOIN RequirementDates Rdate WITH (NOLOCK)      
   ON Rdate.RequirementID = rm.RequirementID      
  LEFT JOIN Selection S WITH (NOLOCK)      
   ON rm.RequirementID = S.RequirementID      
    AND S.CandidateID = @CandidateID      
  LEFT JOIN CandidateRequirementActivityTxn CT WITH (NOLOCK)      
   ON CT.RequirementID = rm.RequirementID      
    AND CT.CandidateID = @CandidateID      
    AND CT.JobActivityTypeID = 2      
  LEFT JOIN SingleSelection ss WITH (NOLOCK)      
   ON ss.SelectionID = S.SelectionID      
  LEFT JOIN ActionMaster A WITH (NOLOCK)      
   ON A.ActionID = ss.ActionID      
  LEFT JOIN JobTitleMaster JT WITH (NOLOCK)      
   ON JT.JobTitleID = rm.JobTitleID      
  LEFT JOIN DepartmentMaster DM WITH (NOLOCK)      
   ON DM.DepartmentID = rm.DepartmentID      
  LEFT JOIN RequirementSkill RQS WITH (NOLOCK)      
   ON RQS.RequirementID = rm.RequirementID      
  LEFT JOIN RequirementLocation RL WITH (NOLOCK)      
   ON RL.RequirementID = rm.RequirementID      
  LEFT JOIN AddressMaster AM WITH (NOLOCK)      
   ON RL.AddressID = AM.AddressID      
  LEFT JOIN vw_SC_AddressDetail vw_Add WITH (NOLOCK)      
   ON vw_Add.AddressID = AM.AddressID      
  LEFT OUTER JOIN ZIPCodeMaster AS ZM      
   ON AM.ZIPCodeID = ZM.ZIPCodeID      
  LEFT OUTER JOIN dbo.CityMaster AS CITYM      
   ON CITYM.CityID = ZM.CityID      
  LEFT OUTER JOIN dbo.StateMaster AS STM      
   ON STM.StateID = CITYM.StateID      
  LEFT OUTER JOIN dbo.RegionMaster AS RG      
   ON STM.RegionID = RG.RegionID      
  LEFT OUTER JOIN CountryMaster COM WITH (NOLOCK)      
   ON AM.CountryID = COM.CountryID      
  LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)      
   ON JTM.JobTypeID = rm.JobTypeID      
  LEFT JOIN RequirementRate RR WITH (NOLOCK)      
   ON RR.RequirementID = rm.RequirementID      
  LEFT JOIN PayRateTypeMaster PRT WITH (NOLOCK)      
   ON PRT.PayRateTypeID = RR.PayRateTypeID      
  LEFT JOIN CurrencyMaster CU WITH (NOLOCK)      
   ON CU.CurrencyID = RR.PayRateToCandidateCurrencyID      
  LEFT JOIN RemoteOptionTypeMaster ROT WITH (NOLOCK)      
   ON ROT.RemoteOptionTypeID = rm.RemoteOptionTypeID      
  LEFT JOIN RequirementIndicator RI WITH (NOLOCK)      
   ON RI.RequirementID = rm.RequirementID      
  LEFT JOIN RequirementStatusTxn RS WITH (NOLOCK)      
   ON RS.RequirementID = rm.RequirementID      
  LEFT JOIN StatusMaster SM WITH (NOLOCK)      
   ON SM.StatusID = RS.StatusID      
  LEFT OUTER JOIN ClientMaster CM WITH (NOLOCK)      
   ON CM.ClientID = rm.ClientID      
      
  LEFT JOIN UserMaster CreateUser WITH (NOLOCK)      
   ON CreateUser.UserID = rm.CreatedBy      
  LEFT JOIN UserMaster ModifiedUser WITH (NOLOCK)      
   ON ModifiedUser.UserID = rm.ModifiedBy      
      
  LEFT JOIN CandidateRequirementActivityTxn Onet WITH (NOLOCK)      
   ON Onet.CandidateID = @CandidateID      
    AND Onet.RequirementID = rm.RequirementID      
    AND Onet.JobActivityTypeID = @OnetID      
  LEFT JOIN PayRateTypeMaster PTM WITH(NOLOCK)     
 ON PTM.PayRateTypeID = RR.PayRateTypeID      
  LEFT JOIN CurrencyMaster CurrM WITH(NOLOCK)     
 ON CurrM.CountryID = RM.CountryID          
  WHERE rm.RequirementID = @RequirementID      
  AND rm.ClientID = @ClientID      
      
  EXEC Usp_SC_Get_JobRequirementShifts @RequirementID;      
      
  SELECT      
   rm.RequirementID      
     ,RCU.FileDocument      
     ,RCU.FileType      
     ,RCU.FileExtension      
     ,RCU.FileName      
  FROM RequirementMaster rm WITH (NOLOCK)      
  INNER JOIN RequirementUpdateClient RCU WITH (NOLOCK)      
   ON RCU.RequirementID = rm.RequirementID      
  WHERE rm.RequirementID = @RequirementID      
  AND rm.ClientID = @ClientID      
  AND RCU.FileDocument IS NOT NULL      
      
  SELECT      
   rm.RequirementID      
     ,RD.FileName      
     ,RD.FileType      
     ,RD.FileExtension      
  FROM RequirementMaster rm WITH (NOLOCK)      
  INNER JOIN RequirementDocument RD WITH (NOLOCK)      
   ON RD.RequirementID = rm.RequirementID      
  WHERE rm.RequirementID = @RequirementID      
  AND rm.ClientID = @ClientID      
      
  SELECT      
   COALESCE(COUNT(CASE      
    WHEN SS.ActionID = 3 AND      
     SM.SubmissionStatus = 2 THEN SS.ActionID      
   END), 0) AS 'Submission'      
     ,COALESCE(COUNT(CASE      
    WHEN SS.ActionID = 3 AND      
     SM.SubmissionStatus = 1 THEN SS.ActionID      
 END), 0) AS 'ReadyToSubmit'      
     ,COALESCE(COUNT(CASE SS.ActionID      
    WHEN 4 THEN SS.ActionID      
   END), 0) AS 'Shortlisted'      
     ,COALESCE(COUNT(CASE SS.ActionID      
    WHEN 5 THEN SS.ActionID      
   END), 0) AS 'Interview'      
     ,COALESCE(COUNT(CASE SS.ActionID      
    WHEN 6 THEN SS.ActionID      
   END), 0) AS 'Offered'      
     ,COALESCE(COUNT(CASE SS.ActionID      
    WHEN 7 THEN SS.ActionID      
   END), 0) AS 'Accepted'      
     ,COALESCE(COUNT(CASE SS.ActionID      
    WHEN 9 THEN SS.ActionID      
   END), 0) AS 'Rejected'      
     ,PotentialMatches = ISNULL((SELECT      
     COUNT(CD.CandidateID)      
    FROM ResumeMatch RSM WITH (NOLOCK)      
    INNER JOIN CandidateMaster CD WITH (NOLOCK)      
     ON RSM.CandidateID = CD.CandidateID      
    WHERE RSM.RequirementID = @RequirementID)      
   , 0)      
     ,QualifiedSubmissions = ISNULL((SELECT      
     SUM(TotalSubmission)      
    FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)      
    WHERE TSubmission.RequirementID = @RequirementID)      
   , 0)      
  FROM requirementMAster RM WITH (NOLOCK)      
  LEFT JOIN Selection S WITH (NOLOCK)      
   ON RM.RequirementID = S.RequirementID      
  LEFT JOIN SingleSelection SS WITH (NOLOCK)      
   ON SS.SelectionID = S.SelectionID      
  LEFT JOIN MultipleSelection MSub WITH (NOLOCK)      
   ON MSub.SelectionID = SS.SelectionID      
    AND MSub.ActionTaken = 3      
  LEFT JOIN SubmissionTXN sTxn WITH (NOLOCK)      
   ON sTxn.MultipleSelectionID = MSub.MultipleSelectionID      
  LEFT JOIN SubmissionMaster SM WITH (NOLOCK)      
   ON SM.SubmissionID = sTxn.SubmissionID      
  WHERE RM.RequirementID = @RequirementID      
  AND RM.ClientID = @ClientID      
  GROUP BY RM.RequirementID      
      
  EXEC Usp_SC_Get_AccountManagerDetailsByReqId @RequirementID      
      
 END TRY      
 BEGIN CATCH      
  EXEC dbo.Usperrorhandling;      
 END CATCH;      
 SET NOCOUNT OFF;      
END

GO

