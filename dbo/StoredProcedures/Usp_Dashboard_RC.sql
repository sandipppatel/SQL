CREATE PROCEDURE [Usp_Dashboard_RC] 
/*
Author		:	HARESH KYADA
Created ON.	:	09/02/2016
Description :	Summery Dashboard FOR RESOURCE COORDINATOR.....
Parameter	:	Test Case 1
		*/
@UserID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		IF OBJECT_ID('tempdb..##tmpClient') IS NOT NULL
			BEGIN
				DROP TABLE ##tmpClient
			END
		IF(@UserID<>0)
			BEGIN
				SELECT cm.ClientID,CM.ClientName into ##tmpClient FROM ClientMaster cm WITH(NOLOCK) 
					INNER JOIN ClientHolding ch WITH(NOLOCK) 
						ON ch.ClientID=cm.ClientID
					INNER JOIN UserMaster um  WITH(NOLOCK) 
						ON um.UserID=ch.ResourceCoordinatorID --RC
					WHERE cm.IsActive=1 and um.UserID=@UserID


				;WITH tmp AS (SELECT RM.RequirementID,RM.ClientID
					, SS.ActionID,COUNT(SS.ActionID) AS CNT
					,ISNULL(OAM.HiringStatusID ,0)HiringStatusID 
						FROM Selection S WITH(NOLOCK)
						INNER JOIN SingleSelection SS WITH(NOLOCK) 
							ON SS.SelectionID=S.SelectionID
						INNER JOIN MultipleSelection MS WITH(NOLOCK)
							ON MS.SelectionID=S.SelectionID
								AND MS.ActionTaken=SS.ActionID
						LEFT JOIN OfferAcceptedTXN oTxn WITH(NOLOCK)
							ON oTxn.MultipleSelectionID=MS.MultipleSelectionID
						LEFT JOIN OfferAcceptedMaster OAM WITH(NOLOCK)
							ON OAM.OfferAcceptedID=oTxn.OfferAcceptedID

						INNER JOIN RequirementMaster RM WITH(NOLOCK)
							ON RM.RequirementID=S.RequirementID
						INNER JOIN RequirementUserTxn rut WITH(NOLOCK)
							ON rut.RequirementID=rm.RequirementID
						INNER JOIN RequirementStatusTxn sut WITH(NOLOCK)
							ON sut.RequirementID=rm.RequirementID
						
						WHERE  MS.ActionTaken IN(3,4,5,7)
							AND sut.StatusID=1  
							AND ms.ActionTakenDate BETWEEN DATEADD(YEAR,-1,GETDATE()) AND GETDATE() 
						GROUP BY RM.RequirementID,SS.ActionID
						,RM.ClientID
						,OAM.HiringStatusID
)	

				SELECT CM.ClientID
						,CM.ClientName
						,Calls=isnull((SELECT  count(0) FROM CandidateCallConversationTxn  cct WITH(NOLOCK)	
							INNER JOIN (SELECT iRM.RequirementID FROM RequirementMaster iRM WITH(NOLOCK)		
								INNER JOIN RequirementStatusTxn sut WITH(NOLOCK)	
									ON sut.RequirementID=iRM.RequirementID
								WHERE iRM.ClientID=CM.ClientID
									--AND sut.StatusID=1 	
							) x on x.RequirementID=cct.RequirementID),0)
						,EmailSent=isnull((SELECT  count(0) FROM EmailToCandidate etc WITH(NOLOCK)	
							 INNER JOIN (SELECT iRM.RequirementID FROM RequirementMaster iRM WITH(NOLOCK)		
								INNER JOIN RequirementStatusTxn sut WITH(NOLOCK)	
									ON sut.RequirementID=iRM.RequirementID
								WHERE sut.StatusID=1 AND iRM.ClientID=CM.ClientID
							) x on x.RequirementID=etc.RequirementID),0)
						
						,Submission=isNull((SELECT sum(CNT)
							 FROM tmp
							 WHERE ActionID=3 and ClientID=CM.ClientID
							 ),0)
						,Shortlisted=isNull((SELECT sum(CNT)
							 FROM tmp
							 WHERE ActionID=4 and ClientID=CM.ClientID
							 ),0)
						,Interview=isNull((SELECT sum(CNT)
							 FROM tmp
							 WHERE ActionID=5 and ClientID=CM.ClientID
							 ),0)
						,Hired=isNull((SELECT sum(CNT)
							 FROM tmp
							 WHERE ActionID=7 and HiringStatusID<>3 and ClientID=CM.ClientID
							 ),0)
						FROM tmp T
					INNER JOIN ##tmpClient CM WITH(NOLOCK)	
						ON CM.ClientID=T.ClientID
					GROUP BY CM.ClientID,CM.ClientName
		
				--SELECT CM.ClientID,CM.ClientName
				--	,isnull((SELECT  count(0) FROM CandidateCallConversationTxn  cct WITH(NOLOCK)	
				--		INNER JOIN (
				--			SELECT iRM.RequirementID FROM RequirementMaster iRM WITH(NOLOCK)		
				--				INNER JOIN RequirementStatusTxn sut WITH(NOLOCK)	
				--					ON sut.RequirementID=iRM.RequirementID
				--				WHERE sut.StatusID=1 	
				--				AND iRM.ClientID=CM.ClientID
				--		) x
				--		on x.RequirementID=cct.RequirementID
				--		),0)as Calls 
				--	 ,isnull((SELECT  count(0) FROM EmailToCandidate etc WITH(NOLOCK)	
				--		 INNER JOIN (
				--			SELECT iRM.RequirementID FROM RequirementMaster iRM WITH(NOLOCK)		
				--				INNER JOIN RequirementStatusTxn sut WITH(NOLOCK)	
				--					ON sut.RequirementID=iRM.RequirementID
				--				WHERE sut.StatusID=1 AND iRM.ClientID=CM.ClientID
				--			) x
				--		on x.RequirementID=etc.RequirementID),0)as EmailSent
				--FROM  ##tmpClient CM WITH(NOLOCK)	
				--GROUP BY CM.ClientID,CM.ClientName
		
				DROP TABLE ##tmpClient
			END
		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		IF (@@ERROR <> 0)
			--Rollback transaction
		EXEC uspErrorHandling
	END CATCH;
END

GO

