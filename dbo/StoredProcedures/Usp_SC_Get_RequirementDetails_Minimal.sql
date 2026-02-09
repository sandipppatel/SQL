
CREATE PROCEDURE [Usp_SC_Get_RequirementDetails_Minimal]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 2024-11-08  
-- Description: Get Requirement Details  
-- EXEC Usp_SC_Get_RequirementDetails_Minimal 9096,2,14342  
-- =============================================  
@RequirementID AS INT = 0,  
@TalentChannelID AS INT = 0,  
@CandidateID AS INT = 0  
AS  
BEGIN  
 SET NOCOUNT ON;  
  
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
   FROM UDF_SC_GetRangamJobReqNo(0, @RequirementID))  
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
    ,TalentChannelId = 2  
    ,ShareUrl = (SELECT  
    URLName  
   FROM dbo.WebsiteURL WITH (NOLOCK)  
   WHERE URLID = 13)  
  + 'rid=' + LTRIM(STR(rm.RequirementID)) + '&tid=2&cid=' + LTRIM(STR(rm.ClientID))  
  
 FROM RequirementMaster rm WITH (NOLOCK)  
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
 LEFT JOIN JobTypeMaster JTM WITH (NOLOCK)  
  ON JTM.JobTypeID = rm.JobTypeID  
 LEFT JOIN RequirementRate RR WITH (NOLOCK)  
  ON RR.RequirementID = rm.RequirementID  
 LEFT JOIN CurrencyMaster CU WITH (NOLOCK)  
  ON CU.CurrencyID = RR.PayRateToCandidateCurrencyID  
 LEFT JOIN PayRateTypeMaster PRT WITH (NOLOCK)  
  ON PRT.PayRateTypeID = RR.PayRateTypeID  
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
 WHERE rm.RequirementID = @RequirementID;  
  
 EXEC Usp_SC_Get_JobRequirementShifts @RequirementID;  
END;

GO

