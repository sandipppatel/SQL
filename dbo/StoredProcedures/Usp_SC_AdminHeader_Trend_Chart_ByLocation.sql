
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Trend_Chart_ByLocation]

/*
Author		: Haresh
Created On	: 30/03/2022
Description	: AdminHeader ReadyToSubmit,submisison,interview details.
Parameters	: 

EXEC  [dbo].[Usp_SC_AdminHeader_Trend_Chart_ByLocation]
	@ClientID=5,
	@DepartmentID=0,
	@StartDate='09/28/2015',
	@EndDate='12/31/2022',
	@LocationID=NULL,
	@CompanyID=1
	
				 
*/
/*
 Srno.		UpdatedBy			UpdatedOn			Comment
 1.			Brijesh				09-June-2025		Replaced StatusID <> 7 with 10 (Pipeline)
 */
@ClientID INT= 0,
@DepartmentID INT= 0,
@StartDate DATETIME= NULL,
@EndDate DATETIME= NULL,
@LocationID VARCHAR(2000)= NULL,
@CompanyID INT= 0
AS
     BEGIN
        BEGIN TRY
        
			DECLARE @tmpLocation TABLE(LocationID INT);

			IF(@CompanyID=0)
				BEGIN
					SET @CompanyID=1
				END
			IF @StartDate IS NULL OR @StartDate = ''
					BEGIN
						SET @StartDate = DATEADD(YEAR, -10, GETDATE());
					END;
				IF @EndDate IS NULL OR @EndDate = ''
				   BEGIN
					   SET @EndDate = GETDATE();
				   END;

			IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )
					BEGIN
						INSERT INTO @tmpLocation(LocationID)
						SELECT SM.StateID FROM dbo.Split(@LocationID, ',') a
						INNER JOIN statemaster sm WITH(NOLOCK)
							ON sm.statename=a.data
					END
				ELSE
					BEGIN
						INSERT INTO @tmpLocation(LocationID)
						SELECT StateID FROM StateMAster WITH (NOLOCK)
					END

			DECLARE @tmpCount TABLE(LocationID INT,Counts int,Stages int);
		
			INSERT INTO @tmpCount(LocationID,Counts,Stages)
			SELECT RLoc.StateID,COUNT(ms.MultipleSelectionID),1               
			FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
				INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
				INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID

				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
			WHERE ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) >= @StartDate
				AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) <= @EndDate
				AND OAM.HiringStatusID = 2
				AND SS.ActionID = 7
				AND Ms.ActionTaken = 7
				AND S.CompanyID = @CompanyID
				AND RM.ClientID = @ClientID
				AND RST.StatusID <> 10     
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))						                             
			GROUP BY RLoc.StateID;
        
			--SUBMISSION COUNT
                
			INSERT INTO @tmpCount(LocationID,Counts,Stages)
			SELECT RLoc.StateID,COUNT(ms.MultipleSelectionID),2 
			FROM MultipleSelection AS MS WITH (NOLOCK)
				INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN dbo.SingleSelection AS SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
				INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON rm.RequirementID = rl.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = rl.AddressID
				INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
			WHERE MS.ActionTaken = 3
				AND SM.SubmissionStatus = 2
				AND SS.ActionID >= 3
				AND (MS.ActionTakenDate BETWEEN @StartDate AND @EndDate)		
				AND RST.StatusID <> 10
				AND S.CompanyID = @CompanyID
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))						
			GROUP BY RLoc.StateID;		
                    
			--INTERVIEW COUNT
			INSERT INTO @tmpCount(LocationID,Counts,Stages)
			SELECT RLoc.StateID,COUNT(ms.MultipleSelectionID),3
			FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = MS.SelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
				INNER JOIN dbo.InterviewTXN AS IT WITH (NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.InterviewMaster AS IM WITH (NOLOCK) ON IT.InterviewID = IM.InterviewID
				INNER JOIN dbo.InterviewResultMaster AS IRM WITH (NOLOCK) ON IRM.InterviewResultID = IM.InterviewResultID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON rm.RequirementID = rl.RequirementID			
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = RL.AddressID
			WHERE(MS.ActionTaken >= 5)
				AND (MS.ActionTaken NOT IN(8, 9, 10))
				AND (MS.ActionTakenDate BETWEEN @StartDate AND @EndDate)
				AND RST.StatusID <> 10
				AND S.CompanyID = @CompanyID
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))						
			GROUP BY RLoc.StateID;
		
			-- Offer Count
			INSERT INTO @tmpCount(LocationID,Counts,Stages)
			SELECT RLoc.StateID,COUNT(ms.MultipleSelectionID),4
			FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID
				INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
				INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON rm.RequirementID = rl.RequirementID			
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = RL.AddressID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
			WHERE ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) >= @StartDate
				AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) <= @EndDate
				AND OAM.HiringStatusID = 1
				AND SS.ActionID = 7
				AND Ms.ActionTaken = 7
				AND RST.StatusID <> 10
				AND S.CompanyID = @CompanyID
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))						
			GROUP BY RLoc.StateID;

	
			;WITH final as (SELECT SM.StateID
				,StateName
				,Hired=(select count(0) FROM @TmpCount S WHERE S.LocationID=SM.StateID And Stages=1)
				,Submission=(select count(0) FROM @TmpCount S WHERE S.LocationID=SM.StateID And Stages=2)
				,Interview=(select count(0) FROM @TmpCount S WHERE S.LocationID=SM.StateID And Stages=3)
				,Offer=(select count(0) FROM @TmpCount S WHERE S.LocationID=SM.StateID And Stages=4)
			FROM StateMAster SM WITH(NOLOCK)
			)
		
			SELECT TOP 5 * FROM final d
			inner join @tmpLocation dd on dd.LocationID=d.StateID
			ORDER BY Submission DESC,Interview DESC,Offer DESC,Hired DESC
         
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

