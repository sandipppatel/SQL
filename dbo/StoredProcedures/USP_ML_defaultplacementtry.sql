
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 

CREATE PROCEDURE [USP_ML_defaultplacementtry]
(

@start_r varchar(20),
@end_r  varchar(20),  
@Jobtitletext varchar(20)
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
            rs.UserID,
            RSUM.DisplayUserName as RSUserName,
            CM.FirstName as CandidateName,
            UM.DisplayUserName as EmailSendBy,
            EmailSent.EmailSentDate,
            rs.RequirementSearchStringID,
                 EmailToCandidateID,EmailSentTypeID,
                 EmploymentExpectedEndDate,EmailSubject,emailreceivedfrom,
                 renew.Modifieddate,
                 EmpuserID,renewuser,EmploymentOATXNID,
                 
                 

               
         CM.CandidateName,
         
         
         
         MS.ActionTaken,
         MS.ActionTakenDate,
         
         UM.UserID as ActionTakenUserID,
         UM.DisplayUserName as ActionTakenUserName,
             RLM.RoleName as ActionTakenUserRole,
             CCT.CandidateID,
             
           CCT.UserID as CandidateCallConversationUserID,
               CCT.CandidateCallConversationDate,
               CCT.CallConversationID,
               CC.TemplateID,
               TM.TemplateTitle,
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
           LEFT JOIN UserMaster RSUM  WITH (NOLOCK) on RSUM.UserID=rs.UserID
           Left Join JobTitleMaster JTM WITH (NOLOCK) on JTM.JobTitleID = RM.JobTitleID
           --LEFT JOIN EmailToCandidate EC WITH (NOLOCK) ON EC.RequirementID = rm.RequirementID
           --LEFT JOIN EmailToCandidateTxn ET  WITH (NOLOCK) ON ET.EmailToCandidateID=EC.EmailToCandidateID
           --LEFT JOIN UserMaster EUM  WITH (NOLOCK) on EUM.UserID=Ec.UserID 
           --LEFT JOIN CandidateMaster ECM on ecm.CandidateID=et.CandidateID
           LEFT JOIN
               (
                       select  
                       RM.RequirementID,                
                       etc.EmailSubject
                       ,ETXN.CandidateID
                       ,ETXN.EmailToCandidateID,etc.EmailSentTypeID,ERFC.CandidateID as emailreceivedfrom
                       ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
                       ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy
                       from EmailToCandidate etc with(nolock)
                                       INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID
                                       Inner join EmailReceiveFromSvcCandidate ERFC with(nolock) on ETXN.CandidateID = ERFC.CandidateID
                                       
                                       left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID
                                       left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID
                                       left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID
                                       INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
                                       --Where etc.RequirementID = 32422 and ETXN.CandidateID = 286159
                                       )EmailSent on EmailSent.RequirementID = s.RequirementID and EmailSent.CandidateID = s.CandidateID
               LEFT JOIN
               (
                       select s.CandidateID,s.RequirementID, ee.EmploymentExpectedEndDate,ee.Modifieddate,ee.UserID as EmpuserID,um.DisplayUserName as renewuser,ee.EmploymentOATXNID 
                       from EmploymentEnd ee with(nolock)
                       inner join EmploymentOfferAcceptedTXN et with(nolock) on ee.EmploymentOATXNID = et.EmploymentOATXNID 
                       inner join OfferAcceptedTXN ot with(nolock) on et.OfferAcceptedTXNID = ot.OfferAcceptedTXNID 
                       inner join MultipleSelection ms with(nolock) on ot.MultipleSelectionID = ms.MultipleSelectionID  
                       inner join Selection s with(nolock) on  ms.SelectionID = s.SelectionID 
                       inner join RequirementMaster rm with(nolock) on s.RequirementID = rm.RequirementID 
                       join UserMaster um with(nolock) on ms.UserID = um.UserID
                       ) renew on renew.CandidateID=cm.CandidateID
               LEFT JOIN CandidateCallConversationtxn CCT WITH (NOLOCK) ON RM.RequirementID = cct.RequirementID
                                        and MS.UserID = CCT.UserID and S.CandidateID = CCT.CandidateID 
                                        LEFT JOIN CallConversation CC WITH (NOLOCK) ON CCT.CallConversationID = CC.CallConversationID 
                                        LEFT JOIN TemplateMaster TM ON CC.TemplateID = TM.TemplateID
                                        
                                        WHERE CAST(RM.CreatedDate AS DATE )  between CAST(@start_r AS DATE) and CAST(@end_r AS DATE)  
								            AND (um.RoleID IN(8, 10, 14))
                                        AND (um.IsActive = 1)
                                        AND (MS.ActionTaken > 1) 
                                        AND TM.IsTemplateActive = 1  
										--AND rm.JobTitleID = @jobtitle
										 AND RTRIM(LTRIM(JTM.JobTitleText)) LIKE RTRIM(LTRIM(@Jobtitletext))    
										                                     
END

GO

