


 
CREATE VIEW [dbo].[Beta_Vw_Candidate_WithoutRCare_EmailCount]
AS
  SELECT cm.CompanyID, cm.CandidateID,
                            
				 InboxCount =
                     (
                         SELECT COUNT(1)
                         FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                              INNER JOIN EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                         WHERE rvcCan.CandidateID = cm.CandidateID
							   AND  rvc.EmailFolderID NOT IN (21,52)
                               AND rvcCan.CompanyID = cm.CompanyID
                     ),
				 ArchiveInboxCount =
				 (
                         SELECT COUNT(1)
                         FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                              INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcCandidate rvcCan WITH (NOLOCK) ON rvcCan.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                         WHERE rvcCan.CandidateID = cm.CandidateID
							  AND  rvc.EmailFolderID NOT IN (21,52)
                     ),

				 OutBoxCount =
                     (
                         SELECT COUNT(1)
                         FROM EmailToCandidate etc WITH (NOLOCK)
                              INNER JOIN EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
						INNER JOIN UserMaster UM1 WITH (NOLOCK) ON ETC.UserID = UM1.UserID
                         WHERE ETXN.CandidateID = cm.CandidateID
                               AND etc.CompanyID = cm.CompanyID
                               AND RoleID NOT IN (23)
                     ),
				 ArchiveOutBoxCount =
				 (
                         SELECT COUNT(1)
                         FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (NOLOCK)
                              INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN WITH (NOLOCK) ON ETXN.EmailToCandidateID = etc.EmailToCandidateID
						INNER JOIN UserMaster UM1 WITH (NOLOCK) ON ETC.UserID = UM1.UserID
                         WHERE ETXN.CandidateID = cm.CandidateID
                               AND etc.CompanyID = cm.CompanyID
                               AND RoleID NOT IN (23)
                     )
				 ,
                      
				 PhoneCount =
                     (
                         SELECT COUNT(1)
                         FROM CallConversation cc WITH (NOLOCK)
                              INNER JOIN CandidateCallConversationTxn ccTxn WITH (NOLOCK) ON ccTxn.CallConversationID = cc.CallConversationID
                              INNER JOIN UserMaster UM1 WITH (NOLOCK) ON ccTxn.UserID = UM1.UserID
                         WHERE ccTxn.CandidateID = cm.CandidateID
                               AND ccTxn.CompanyID = cm.CompanyID
                               AND UM1.RoleID NOT IN (23)
                     ),

                           
                      SMSCount =
                     (
                         SELECT COUNT(1)
                         FROM SMSMaster SMS WITH (NOLOCK)
                              INNER JOIN UserMaster um WITH (NOLOCK) ON um.UserID = SMS.UserID
                         WHERE SMS.CandidateID = cm.CandidateID
                               AND SMS.CompanyID = cm.CompanyID
                               AND UM.RoleID NOT IN (23)
                     )

                     FROM CandidateMaster cm WITH (NOLOCK)

GO

