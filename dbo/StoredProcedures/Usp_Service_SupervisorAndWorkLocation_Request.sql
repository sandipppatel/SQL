


CREATE PROCEDURE  [dbo].[Usp_Service_SupervisorAndWorkLocation_Request]
/*
Author       :	Haresh
Updated On   :	15/09/2017
Description  :	send email to hired candidate for update work location and supervisor detail
Parameters   :  Exec [Usp_Service_SupervisorAndWorkLocation_Request]
*/    
AS
BEGIN
       BEGIN TRY
             SET NOCOUNT ON
             --- email to candidate update location body is null

             DECLARE @minCan INT
             DECLARE @maxCan INT
             DECLARE @CandidateID INT=0
             Declare @Emailto varchar(255)

             SELECT cm.Email
                    ,cm.CandidateID
                    ,ROW_NUMBER() over (order by cm.candidateID) as rowid
                    into #tblCandidate
                      FROM EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK)
                           inner join Employment EE WITH(NOLOCK)
                                 ON EE.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)
                                 ON ESD.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentDetail  ED WITH(NOLOCK)
                                 ON ed.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK)
                                 ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
                           INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
                                 ON EOAT.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
                           LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
                                 ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK)
                                 ON OAM.HiringStatusID = HSM.HiringStatusID
                           INNER JOIN MultipleSelection MS WITH(NOLOCK)
                                 ON MS.MultipleSelectionID=OAT.MultipleSelectionID
                           INNER JOIN Selection ss WITH(NOLOCK)
                                 ON ss.SelectionID=ms.SelectionID
                           INNER JOIN CandidateMaster CM WITH(NOLOCK)
                                 ON cm.CandidateID=Ss.CandidateID
                           left join CandidatePortal CP WITH(NOLOCK)
                                 ON CP.CandidateID = CM.CandidateID
                           left join RequirementMaster rm WITH(NOLOCK)
                                ON RM.RequirementID = ss.RequirementID
                           left join ClientMaster cl WITH(NOLOCK)
                                ON CL.ClientID = RM.ClientID
                           left join RequirementUserTxn rut WITH(NOLOCK)
                                 ON rut.RequirementID=ss.RequirementID
                           left join UserMaster um WITH(NOLOCK)
                                 on um.UserID=rut.AccountManager
                           LEFT OUTER JOIN (SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
                                                     RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
                                                     FROM EmploymentEnd
                                                     ) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID   AND destrank=1							 
                           WHERE EPS.EmploymentProjectStatusMasterID  IN (1,10,11)
                                 AND HSM.HiringStatusID = 2
                                 AND (a.EmploymentExpectedEndDate > GETDATE()
                                        OR a.EmploymentExpectedEndDate is null)
                                 AND (ESD.SupervisorName is null or esd.SupervisorEmail is null
                                 or ed.WorkEmail is null or ed.WorkPhone is null)
                                 AND DATEDIFF(day,ee.EmploymentStartDate,GETDATE())>0
                                 AND CL.ClientAccountTypeID = 1 ------  ONLY FOR RCI CA
                                 AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
								 AND CL.ClientID NOT IN (110,196) -- Removed RCI Employees and Client Name(The Hatford)
								 --AND EmailSentTypeID <> 11  ------PATINDEX('%URGENT – Contact/Work Details Required%',ETC.EmailSubject) = 0 
								 AND NOT EXISTS(SELECT 1 FROM EmailToCandidateTxn ECTxn WITH(NOLOCK)  
									LEFT JOIN EmailToCandidate ETC WITH(NOLOCK) ON  ETC.EmailToCandidateID = ECTxn.EmailToCandidateID
									WHERE  ECTxn.CandidateID = CM.CandidateID AND EmailSentTypeID <> 11)

             SELECT @minCan = 1, @maxCan = COUNT(rowid)
             FROM #tblCandidate
             WHILE (@maxCan >= @minCan  )
                           BEGIN
                                 SELECT @CandidateID = CandidateID,@Emailto=email
                                 FROM #tblCandidate
                                 WHERE rowId = @maxCan
                                 IF(@CandidateID<>0)
                                        BEGIN
                                               INSERT INTO [dbo].[EmailToCandidate]
                                                       (
                                                              [FromEmailID]
                                                            ,[EmailTo]
                                                            ,[EmailSubject]
                                                            ,[EmailBody]
                                                            ,[EmailSentDate]
                                                            ,[EmailSentTypeID]
                                                            ,[RequirementID]
                                                            ,[UserID]
                                                       ) 
                                                VALUES
                                                       (
                                                             22
                                                            ,@Emailto
                                                            ,'URGENT – Contact/Work Details Required'
                                                            ,null
                                                            ,GETDATE()
                                                            ,11 
                                                            ,null
                                                            ,55
                                                       )

                                                     declare @EmailtoCandidateID int
                                                     Set  @EmailtoCandidateID =  IDENT_CURRENT('EmailToCandidate')
                                                     insert into EmailToCandidateTxn(EmailToCandidateID,CandidateID)
                                                     select @EmailtoCandidateID,@CandidateID
                                        END

                                 SET @CandidateID=0

                                 SET @maxCan = @maxCan - 1                           

                           END
             --====================================================
			 
             SELECT  EOAt.EmploymentOATXNID
                    ,cm.Email
                    ,cm.CandidateID
                    ,cm.FirstName
					,DisplayUserName=isnull(um.DisplayUserName,'Hetal')
                    ,UserEmail=isnull(um.UserEmail,'hetal@rangam.com')
                    ,DayDiff=DATEDIFF(day,ee.EmploymentStartDate,GETDATE())
                      FROM EmploymentOfferAcceptedTXN EOAT
                           inner join Employment EE WITH(NOLOCK)
                                 ON EE.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentSupervisorDetail ESD WITH(NOLOCK)
                                 ON ESD.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentDetail  ED WITH(NOLOCK)
                                 ON ed.EmploymentOATXNID=EOAT.EmploymentOATXNID
                           LEFT JOIN EmploymentProjectStatusDetail EPS WITH (NOLOCK)
                                 ON EPS.EmploymentOATXNID = EOAT.EmploymentOATXNID
                           INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
                                 ON EOAT.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
                           LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK)
                                 ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                           LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK)
                                 ON OAM.HiringStatusID = HSM.HiringStatusID
                           INNER JOIN MultipleSelection MS WITH(NOLOCK)
                                 ON MS.MultipleSelectionID=OAT.MultipleSelectionID
                           INNER JOIN Selection ss WITH(NOLOCK)
                                 ON ss.SelectionID=ms.SelectionID
                           INNER JOIN CandidateMaster CM WITH(NOLOCK)
                                 ON cm.CandidateID=Ss.CandidateID
                           left join CandidatePortal CP WITH(NOLOCK)
                                 ON CP.CandidateID = CM.CandidateID
                           left join RequirementMaster rm WITH(NOLOCK)
                                ON RM.RequirementID = ss.RequirementID
                           left join ClientMaster cl WITH(NOLOCK)
                                ON CL.ClientID = RM.ClientID
                           left join RequirementUserTxn rut WITH(NOLOCK)
                                 ON rut.RequirementID=ss.RequirementID
                           left join UserMaster um WITH(NOLOCK)
                                 on um.UserID=rut.AccountManager
							LEFT OUTER JOIN (SELECT EmploymentOATXNID,EmploymentExpectedEndDate,
                                                RANK() OVER (PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc) destrank
                                                FROM EmploymentEnd
                                                ) a ON a.EmploymentOATXNID = EOAT.EmploymentOATXNID   AND destrank=1
                           WHERE EPS.EmploymentProjectStatusMasterID  IN (1,10,11)
                                 AND HSM.HiringStatusID = 2
                                 AND (a.EmploymentExpectedEndDate > GETDATE()
                                        OR a.EmploymentExpectedEndDate is null)
                                 AND (ESD.SupervisorName is null or esd.SupervisorEmail is null
                                 or ed.WorkEmail is null or ed.WorkPhone is null)
                                 AND DATEDIFF(day,ee.EmploymentStartDate,GETDATE())>0
                                 AND CL.ClientAccountTypeID = 1 ----  ONLY FOR RCI CA
                                 AND CP.PortalNameID NOT IN (11,12,17) ------  NOT FOR VETERANCE CANDIDATE ( 11 = RCI Veteran, 12 = SourceVets (ViaQuest), 17 = ViaQuest(Payroll))
								 AND CL.ClientID NOT IN (110,196) -- Removed RCI Employees and  CLIENT NAME(The Hartford) 
								 AND NOT EXISTS(SELECT 1 FROM EmailToCandidateTxn ECTxn WITH(NOLOCK)  
									LEFT JOIN EmailToCandidate ETC WITH(NOLOCK) ON  ETC.EmailToCandidateID = ECTxn.EmailToCandidateID
									WHERE  ECTxn.CandidateID = CM.CandidateID AND EmailSentTypeID <> 11)
             SET NOCOUNT OFF
       END TRY
       BEGIN CATCH
             EXEC uspErrorHandling
       END CATCH;
END

GO

