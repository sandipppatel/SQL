


 
CREATE VIEW [dbo].[Beta_Vw_Candidate_All_EmailCount]
AS
  SELECT cm.CompanyID, cm.CandidateID,
                            InboxCount =
                     (
                         SELECT COUNT(1)
                         FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                              INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                         WHERE rvcCan.CandidateID = cm.CandidateID
							   AND  rvc.EmailFolderID NOT IN (21)
                               AND rvcCan.CompanyID = cm.CompanyID
                     ),
				  ArchiveInboxCount =
				 (
                         SELECT COUNT(1)
                         FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                              INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                         WHERE rvcCan.CandidateID = cm.CandidateID
							   AND  rvc.EmailFolderID NOT IN (21)
                     ),
				 
				 OutBoxCount =
                     (
                         SELECT COUNT(1)
                         FROM EmailToCandidate etc WITH (NOLOCK)
                              INNER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
                         WHERE ETXN.CandidateID = cm.CandidateID
                               AND etc.CompanyID = cm.CompanyID
                     ),
				  ArchiveOutBoxCount =
				 (
                         SELECT COUNT(1)
                         FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (NOLOCK)
                              INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
                         WHERE ETXN.CandidateID = cm.CandidateID
                               AND etc.CompanyID = cm.CompanyID
                     ),
                     
				 PhoneCount =
                     (
                         SELECT COUNT(1)
                         FROM CallConversation cc WITH (NOLOCK)
                              INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID
                         WHERE ccTxn.CandidateID = cm.CandidateID
                               AND ccTxn.CompanyID = cm.CompanyID
                     ),

                     SMSCount =
                     (
                         SELECT COUNT(1)
                         FROM SMSMaster SMS WITH (NOLOCK)
                         WHERE SMS.CandidateID = cm.CandidateID
                               AND SMS.CompanyID = cm.CompanyID
                     ) 
				  

                     FROM CandidateMaster cm WITH (NOLOCK)

GO

