
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 

CREATE PROCEDURE [USP_ML_defaultsmart]
(

@start_r datetime,
@end_r  datetime,  
@jobtitle int
--Input parameter ,  Studentid of the student
--@studentname VARCHAR (200) OUT,    -- Output parameter to collect the student name
--@StudentEmail VARCHAR (200)OUT     -- Output Parameter to collect the student email
)
AS
BEGIN

    SELECT 
        S.RequirementID,
        RM.JobTitleID,
        --RM.SubjectLine,
        --rs.SearchString,
        --rs.CreatedDate,
        --rm.RequirementCode,
        --rm.RequirementDuration,
		s.CandidateID,
        --rs.UserID,
        --CM.FirstName as CandidateName,
		-- UM.DisplayUserName as EmailSendBy,
		-- EmailSent.EmailSentDate,
		EmploymentExpectedEndDate,
		renew.Modifieddate,
		EmpuserID,renewuser,EmploymentOATXNID,
		CM.CandidateName,
		MS.ActionTaken,
		MS.ActionTakenDate,      
		UM.UserID as ActionTakenUserID,
		UM.DisplayUserName as ActionTakenUserName,
        RLM.RoleName as ActionTakenUserRole,
        --CCT.CandidateID,
		-- CCT.UserID as CandidateCallConversationUserID,
        -- CCT.CandidateCallConversationDate,
        -- CCT.CallConversationID,
        -- CC.TemplateID,
        -- TM.TemplateTitle,
        RAUM.DisplayUserName as RequirementAssignTo,
        RAT.RequirementAssignDate
	FROM Selection S WITH (NOLOCK)
		INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.USERID = MS.UserID
		INNER JOIN RoleMaster RLM WITH (NOLOCK) ON RLM.RoleID = UM.RoleID
		INNER JOIN vw_CandidateBasicDetail CM WITH (NOLOCK)  ON CM.CandidateID = S.CandidateID
		INNER JOIN RequirementMaster AS rm WITH (NOLOCK)  ON S.RequirementID = rm.RequirementID
		INNER JOIN ClientMaster AS CLM WITH (NOLOCK)  ON RM.ClientID = CLM.ClientID
		INNER JOIN ClientAddressTxn AS CA WITH (NOLOCK)  ON CLM.ClientID = CA.ClientID
		INNER JOIN AddressMaster AS AM WITH (NOLOCK)  ON CA.AddressID = AM.AddressID
		INNER JOIN ZIPCodeMaster AS ZM WITH (NOLOCK)  ON AM.ZIPCodeID = ZM.ZIPCodeID
		INNER JOIN CityMaster CT WITH (NOLOCK) ON ZM.CityID = CT.CityID
		INNER JOIN StateMaster AS SM WITH (NOLOCK)  ON CT.StateID = SM.StateID
		LEFT JOIN RequirementAssignTxn AS RAT WITH (NOLOCK) ON RAT.RequirementID = S.RequirementID
		LEFT JOIN UserMaster RAUM  WITH (NOLOCK) ON RAT.UserID = RAUM.UserID
		LEFT JOIN RequirementSearchString rs WITH (NOLOCK) ON rs.RequirementID =rm.RequirementID
		LEFT JOIN
			(
				SELECT  
					RM.RequirementID
                    ,ETXN.CandidateID 
                    ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
                    ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy
				FROM EmailToCandidate etc WITH(NOLOCK)
					INNER JOIN EmailToCandidateTxn ETXN WITH(NOLOCK) ON ETXN.EmailToCandidateID=etc.EmailToCandidateID
                    LEFT OUTER JOIN EmailToCandidateReadFlag ERF WITH(NOLOCK) ON ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID
                    LEFT OUTER JOIN CandidateMaster cm WITH(NOLOCK) ON cm.CandidateID=ETXN.CandidateID
                    LEFT OUTER JOIN RequirementMaster rm WITH(NOLOCK) ON rm.RequirementID=etc.RequirementID
                    INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
                                    
           )EmailSent ON EmailSent.RequirementID = s.RequirementID 
			AND EmailSent.CandidateID = s.CandidateID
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
				inner join EmploymentOfferAcceptedTXN et WITH(NOLOCK) ON ee.EmploymentOATXNID = et.EmploymentOATXNID 
				inner join OfferAcceptedTXN ot WITH(NOLOCK) ON et.OfferAcceptedTXNID = ot.OfferAcceptedTXNID 
				inner join MultipleSelection ms WITH(NOLOCK) ON ot.MultipleSelectionID = ms.MultipleSelectionID  
				inner join Selection s WITH(NOLOCK) ON  ms.SelectionID = s.SelectionID 
				inner join RequirementMaster rm WITH(NOLOCK) ON s.RequirementID = rm.RequirementID 
				inner join UserMaster um WITH(NOLOCK) ON ms.UserID = um.UserID
           ) renew ON renew.CandidateID=cm.CandidateID
		WHERE CAST(RM.CreatedDate AS DATE )  
			BETWEEN CAST(@start_r AS DATE) AND CAST(@end_r AS DATE) 
			AND (um.RoleID IN(8, 10, 14))
            AND (um.IsActive = 1)
            AND (MS.ActionTaken > 1) 
            AND rm.JobTitleID = @jobtitle
END

GO

