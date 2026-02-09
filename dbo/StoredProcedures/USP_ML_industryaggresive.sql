
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 

CREATE PROCEDURE [USP_ML_industryaggresive]
(

@start_r datetime,
@end_r  datetime, 
@category VARCHAR(50)
--Input parameter ,  Studentid of the student
--@studentname VARCHAR (200) OUT,    -- Output parameter to collect the student name
--@StudentEmail VARCHAR (200)OUT     -- Output Parameter to collect the student email
)
AS
BEGIN
	SELECT 
		S.RequirementID,
        RM.JobTitleID,
        RM.SubjectLine,
        rs.SearchString,
        rs.CreatedDate,
        rm.RequirementCode,
        rm.RequirementDuration,
        s.CandidateID,
        rs.UserID,C.CategoryName,
        RSUM.DisplayUserName AS RSUserName,
        CM.FirstName AS CandidateName,
        UM.DisplayUserName AS EmailSendBy,
        EmailSent.EmailSentDate,c.CategoryName,
        rs.RequirementSearchStringID,
        EmailToCandidateID,EmailSentTypeID,
        EmploymentExpectedEndDate,EmailSubject,emailreceivedfrom,
        renew.Modifieddate,
        EmpuserID,renewuser,EmploymentOATXNID,
        CM.CandidateName,
        MS.ActionTaken,
        MS.ActionTakenDate,    
        UM.UserID AS ActionTakenUserID,
        UM.DisplayUserName AS ActionTakenUserName,
        RLM.RoleName AS ActionTakenUserRole,
        CCT.CandidateID,         
        CCT.UserID AS CandidateCallConversationUserID,
        CCT.CandidateCallConversationDate,
        CCT.CallConversationID,
        CC.TemplateID,
        TM.TemplateTitle,
        RAUM.DisplayUserName AS RequirementAssignTo,
        RAT.RequirementAssignDate
	FROM Selection S WITH (NOLOCK)
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
        INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.USERID = MS.UserID
        INNER JOIN RoleMaster RLM WITH (NOLOCK) ON RLM.RoleID = UM.RoleID
		INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK)  ON CM.CandidateID = S.CandidateID
        INNER JOIN RequirementMaster AS rm WITH (NOLOCK)  ON S.RequirementID = rm.RequirementID
        INNER JOIN CategoryMaster c  on rm.CategoryID = c.CategoryID
        INNER JOIN ClientMaster AS CLM WITH (NOLOCK)  ON RM.ClientID = CLM.ClientID
        INNER JOIN ClientAddressTxn AS CA WITH (NOLOCK)  ON CLM.ClientID = CA.ClientID
        INNER JOIN AddressMaster AS AM WITH (NOLOCK)  ON CA.AddressID = AM.AddressID
        INNER JOIN ZIPCodeMaster AS ZM WITH (NOLOCK)  ON AM.ZIPCodeID = ZM.ZIPCodeID
        INNER JOIN CityMaster CT WITH (NOLOCK) ON ZM.CityID = CT.CityID
        INNER JOIN StateMaster AS SM WITH (NOLOCK)  ON CT.StateID = SM.StateID
        LEFT JOIN RequirementAssignTxn AS RAT WITH (NOLOCK) ON RAT.RequirementID = S.RequirementID
        LEFT JOIN UserMaster RAUM  WITH (NOLOCK) ON RAT.UserID = RAUM.UserID
        LEFT JOIN RequirementSearchString rs WITH (NOLOCK) ON rs.RequirementID =rm.RequirementID
        LEFT JOIN UserMaster RSUM  WITH (NOLOCK) on RSUM.UserID=rs.UserID
        --LEFT JOIN EmailToCandidate EC WITH (NOLOCK) ON EC.RequirementID = rm.RequirementID
        --LEFT JOIN EmailToCandidateTxn ET  WITH (NOLOCK) ON ET.EmailToCandidateID=EC.EmailToCandidateID
        --LEFT JOIN UserMaster EUM  WITH (NOLOCK) on EUM.UserID=Ec.UserID 
        --LEFT JOIN CandidateMaster ECM on ecm.CandidateID=et.CandidateID
        LEFT JOIN
			(
				SELECT  
					RM.RequirementID,                
                    etc.EmailSubject
                    ,ETXN.CandidateID
                    ,ETXN.EmailToCandidateID,etc.EmailSentTypeID,ERFC.CandidateID as emailreceivedfrom
                    ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
                    ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy
				FROM EmailToCandidate etc WITH(NOLOCK)
					INNER join EmailToCandidateTxn ETXN WITH(NOLOCK) ON ETXN.EmailToCandidateID=etc.EmailToCandidateID
                    Inner join EmailReceiveFromSvcCandidate ERFC WITH(NOLOCK) ON ETXN.CandidateID = ERFC.CandidateID
                    LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH(NOLOCK) ON ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID
                    LEFT OUTER JOIN CandidateMaster cm WITH(NOLOCK) ON cm.CandidateID=ETXN.CandidateID
                    LEFT OUTER JOIN RequirementMaster rm WITH(NOLOCK) ON rm.RequirementID=etc.RequirementID
                    INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID)EmailSent on EmailSent.RequirementID = s.RequirementID and EmailSent.CandidateID = s.CandidateID
		LEFT JOIN
			(
				SELECT s.CandidateID,
					s.RequirementID, 
					ee.EmploymentExpectedEndDate,
					ee.Modifieddate,
					ee.UserID AS EmpuserID,
					um.DisplayUserName AS renewuser,
					ee.EmploymentOATXNID 
                FROM EmploymentEnd ee WITH(NOLOCK)
					INNER JOIN EmploymentOfferAcceptedTXN et WITH(NOLOCK) ON ee.EmploymentOATXNID = et.EmploymentOATXNID 
					INNER JOIN OfferAcceptedTXN ot WITH(NOLOCK) ON et.OfferAcceptedTXNID = ot.OfferAcceptedTXNID 
					INNER JOIN MultipleSelection ms WITH(NOLOCK) ON ot.MultipleSelectionID = ms.MultipleSelectionID  
					INNER JOIN Selection S WITH(NOLOCK) ON  ms.SelectionID = s.SelectionID 
					INNER JOIN RequirementMaster rm WITH(NOLOCK) ON s.RequirementID = rm.RequirementID 
					JOIN UserMaster um WITH(NOLOCK) ON ms.UserID = um.UserID
			) renew ON renew.CandidateID=cm.CandidateID
		LEFT JOIN CandidateCallConversationtxn CCT WITH (NOLOCK) ON RM.RequirementID = cct.RequirementID
			and MS.UserID = CCT.UserID and S.CandidateID = CCT.CandidateID 
		LEFT JOIN CallConversation CC WITH (NOLOCK) ON CCT.CallConversationID = CC.CallConversationID 
        LEFT JOIN TemplateMaster TM ON CC.TemplateID = TM.TemplateID
        WHERE CAST(RM.CreatedDate AS DATE )  
			BETWEEN CAST(@start_r AS DATE) AND CAST(@end_r AS DATE) 
			AND (um.RoleID IN(8, 10, 14))
            AND (um.IsActive = 1)
            AND (MS.ActionTaken > 1) 
            AND TM.IsTemplateActive = 1 AND c.CategoryName = @category
                             
END

GO

