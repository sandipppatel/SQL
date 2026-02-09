
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 

CREATE PROCEDURE [USP_ML_hardtoplace]
(

@start_r datetime,
@end_r  datetime  

--Input parameter ,  Studentid of the student
--@studentname VARCHAR (200) OUT,    -- Output parameter to collect the student name
--@StudentEmail VARCHAR (200)OUT     -- Output Parameter to collect the student email
)
AS
BEGIN
	SELECT
		RM.JobTitleID
		,rs.SearchString
		,RM.RequirementCode
		,UM.DisplayUserName as ActionTakenUserName
		,CCT.UserID as CandidateCallConversationUserID
		,UM.UserID as ActionTakenUserID
		,MS.ActionTaken
		,UM.DisplayUserName EmailSendBy
		,JTM.JobTitleText
		--,emailSend.DisplayUserName as EmailSendBy
		--S.RequirementID,
  --      RM.JobTitleID,
  --      RM.SubjectLine,
  --      rs.SearchString,
  --      rs.CreatedDate,
  --      rm.RequirementCode,
  --      rm.RequirementDuration,
  --      s.CandidateID,
  --      rs.UserID,
  --      RSUM.DisplayUserName AS RSUserName,
  --      CM.FirstName AS CandidateName,
  --      UM.DisplayUserName AS EmailSendBy,
  --      EmailSent.EmailSentDate,
  --      rs.RequirementSearchStringID,
  --      EmailToCandidateID,
		----EmailSentTypeID,
  --      EmploymentExpectedEndDate,
		----EmailSubject
		----,emailreceivedfrom,
  --      renew.Modifieddate,
  --      EmpuserID,
		----renewuser,
		----EmploymentOATXNID,
  --      CM.CandidateName,
		--MS.ActionTaken,
		--MS.ActionTakenDate,
		--UM.UserID as ActionTakenUserID,
		--UM.DisplayUserName as ActionTakenUserName,
  --      RLM.RoleName as ActionTakenUserRole,
  --      CCT.CandidateID,             
		--CCT.UserID as CandidateCallConversationUserID
  --      --CCT.CandidateCallConversationDate,
  --      --CCT.CallConversationID,
  --      --CC.TemplateID,
  --      --TM.TemplateTitle,
  --      --RAUM.DisplayUserName as RequirementAssignTo,
  --      --RAT.RequirementAssignDate
	FROM Selection S WITH (NOLOCK)
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
        INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.USERID = MS.UserID
        INNER JOIN RoleMaster RLM WITH (NOLOCK) ON RLM.RoleID = UM.RoleID
		INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK)  ON CM.CandidateID = S.CandidateID
        INNER JOIN RequirementMaster AS rm WITH (NOLOCK)  ON S.RequirementID = rm.RequirementID
		INNER JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID=RM.JobTitleID
        INNER JOIN ClientMaster AS CLM WITH (NOLOCK)  ON RM.ClientID = CLM.ClientID
        INNER JOIN ClientAddressTxn AS CA WITH (NOLOCK)  ON CLM.ClientID = CA.ClientID
        INNER JOIN AddressMaster AS AM WITH (NOLOCK)  ON CA.AddressID = AM.AddressID
        INNER JOIN ZIPCodeMaster AS ZM WITH (NOLOCK)  ON AM.ZIPCodeID = ZM.ZIPCodeID
        INNER JOIN CityMaster CT WITH (NOLOCK) ON ZM.CityID = CT.CityID
        INNER JOIN StateMaster AS SM WITH (NOLOCK)  ON CT.StateID = SM.StateID
        LEFT JOIN RequirementAssignTxn AS RAT WITH (NOLOCK) ON RAT.RequirementID = S.RequirementID
        LEFT JOIN UserMaster RAUM  WITH (NOLOCK) ON RAT.UserID = RAUM.UserID

        LEFT JOIN 
			( select distinct SearchString,RequirementID from 
				RequirementSearchString rs WITH (NOLOCK) 
				
			)rs on rs.RequirementID=rm.RequirementID 
  --      LEFT JOIN EmailToCandidate  ET WITH (NOLOCK) ON et.RequirementID=s.RequirementID
		--LEFT JOIN EmailToCandidateTxn etx  WITH (NOLOCK) ON etx.EmailToCandidateID=et.EmailToCandidateID
		--	AND etx.CandidateID=s.CandidateID 
		--LEFT JOIN UserMaster emailSend  WITH (NOLOCK) ON emailSend.UserID=et.UserID 
        --LEFT JOIN EmailToCandidate EC WITH (NOLOCK) ON EC.RequirementID = rm.RequirementID
        --LEFT JOIN EmailToCandidateTxn ET  WITH (NOLOCK) ON ET.EmailToCandidateID=EC.EmailToCandidateID
        --LEFT JOIN UserMaster EUM  WITH (NOLOCK) on EUM.UserID=Ec.UserID 
        --LEFT JOIN CandidateMaster ECM on ecm.CandidateID=et.CandidateID        
		
		LEFT JOIN CandidateCallConversationtxn CCT WITH (NOLOCK) ON RM.RequirementID = cct.RequirementID
	        AND MS.UserID = CCT.UserID and S.CandidateID = CCT.CandidateID 
        LEFT JOIN CallConversation CC WITH (NOLOCK) ON CCT.CallConversationID = CC.CallConversationID 
        LEFT JOIN TemplateMaster TM ON CC.TemplateID = TM.TemplateID
        WHERE CAST(RM.CreatedDate AS DATE )  
			BETWEEN CAST(@start_r AS DATE) AND CAST(@end_r AS DATE) 
			AND (um.RoleID IN(8, 10, 14))
			AND (um.IsActive = 1)
			AND (MS.ActionTaken > 1) 
			AND TM.IsTemplateActive = 1                              
END

GO

