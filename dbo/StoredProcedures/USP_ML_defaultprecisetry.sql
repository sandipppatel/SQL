
/* 
Stored Procedure GetstudentnameInOutputVariable is modified to collect the
email address of the student with the help of the Alert Keyword
*/ 
CREATE PROCEDURE [USP_ML_defaultprecisetry]
(

@start_r datetime,
@end_r  datetime,  
@Jobtitletext varchar(20)
--Input parameter ,  Studentid of the student
--@studentname VARCHAR (200) OUT,    -- Output parameter to collect the student name
--@StudentEmail VARCHAR (200)OUT     -- Output Parameter to collect the student email
)
AS
BEGIN

    SELECT 
             --CLM.ClientName,
        -- AM.Address1,
        -- CT.CityName,
      --   SM.StateShortName,
            S.RequirementID,
        -- ZM.ZIPCode,
          --    RM.JobTitleID,
       --  RM.SubjectLine,
         rs.SearchString,
         rs.CreatedDate,
       --  rm.RequirementCode,
       rm.RequirementDuration,
      -- s.CandidateID,
       rs.UserID,
          RSUM.DisplayUserName AS RSUserName,
          rs.RequirementSearchStringID,
      -- CM.FirstName as CandidateName,
       UM.DisplayUserName as EmailSendBy,
       EmailSent.EmailSentDate,
       EmailToCandidateID,
       EmailSubject,
       EmailSentTypeID,
          emailreceivedfrom,
          emailreceivedID,
       
         CM.CandidateID,
   

       MS.ActionTaken,
       MS.ActionTakenDate,

       UM.UserID as ActionTakenUserID,
       UM.DisplayUserName as ActionTakenUserName,
       RLM.RoleName as ActionTakenUserRole,
   
       CCT.UserID as CandidateCallConversationUserID,
          CCT.CandidateCallConversationDate,
          CCT.CallConversationID,
      

 
       RAUM.DisplayUserName as RequirementAssignTo
   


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
                     ,etc.EmailSentTypeID
                    ,ETXN.CandidateID
                                  ,ERFC.CandidateID as emailreceivedfrom
                                  ,ERFC.EmailReceiveFromsvcID as emailreceivedID
                    ,ETXN.EmailToCandidateID
                    ,FORMAT(etc.EmailSentDate , 'MM/dd/yyyy HH:mm:ss') AS EmailSentDate
                    ,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SentBy
                                  
               from EmailToCandidate etc with(nolock)
                                   INNER join EmailToCandidateTxn ETXN with(nolock) on ETXN.EmailToCandidateID=etc.EmailToCandidateID
                                                          Inner join EmailReceiveFromSvcCandidate ERFC with(nolock) on ETXN.CandidateID = ERFC.CandidateID
                                   left outer join EmailToCandidateReadFlag ERF with(nolock) on ETXN.EmailToCandidateTxnID=ERF.EmailToCandidateTxnID
                                   left outer join CandidateMaster cm with(nolock) on cm.CandidateID=ETXN.CandidateID
                                   left outer join RequirementMaster rm with(nolock) on rm.RequirementID=etc.RequirementID
                                   INNER JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
                               --     Where etc.RequirementID = 32422 and ETXN.CandidateID = 286159
           )EmailSent on EmailSent.RequirementID = s.RequirementID and EmailSent.CandidateID = s.CandidateID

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

