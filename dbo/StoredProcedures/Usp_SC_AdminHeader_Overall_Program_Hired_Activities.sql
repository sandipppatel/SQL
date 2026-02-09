

CREATE PROCEDURE [Usp_SC_AdminHeader_Overall_Program_Hired_Activities] 
--===========================================================
--Author		: Haresh Kyada
--Updated On	: 01/13/2022
--Description	: Get detail of Admin Header...
--Parameters	: Exec [Usp_SC_AdminHeader_Overall_Program_Hired_Activities] null,'01/01/2021','12/31/2021',1,1307,0,0
--===========================================================
--DECLARE
@LocationID VARCHAR(1000) = NULL,
@StartDate DATETIME= NULL, --'01/01/2021',
@EndDate DATETIME= NULL, --'12/31/2021',
@CompanyID INT= 1,
@ClientID INT= 0,
@RequirementID INT=0,
@DepartmentID INT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			
			DECLARE @tmpLocation TABLE(LocationID INT);
			
			DECLARE @activeHeadCount INT=0,
				@TotHired INT = 0, 
				@TotDirectHired INT, 
				@TotContingentHired INT, 
				@TotConvertToPerm INT= 0,
				@TotConcluded INT = 0,
				@TotNotHired INT = 0,
				@TotalTerminated INT= 0,
				@TotalContractorResignation INT= 0,
				@TotalAssignmentCompletedCount INT= 0; 


			IF(@StartDate IS NULL)
				BEGIN
					SET @StartDate=GETDATE()
				END
			IF(@EndDate IS NULL)
				BEGIN
					SET @EndDate=GETDATE()
				END

			SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)					
			SET @EndDate = DATEADD(ms, 86399997, @EndDate);
 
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
            
             IF @CompanyID = 0
                OR @CompanyID IS NULL
                 BEGIN
                     SET @CompanyID = 1;
                 END;
			
			IF @ClientID > 0
					BEGIN
						DECLARE @CID INT = -1
						select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID 					
						SET @ClientID = @CID						
					END
             
    --      SELECT @TotHired = COUNT(0)
    --         FROM dbo.OfferAcceptedMaster OAM WITH (NOLOCK)
				--  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
    --              INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.MultipleSelectionID= OAT.MultipleSelectionID
				--  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID                  
    --              INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID= SS.SelectionID
				--  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
    --              INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
    --              INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
    --              INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
    --              LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
    --              LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
    --              INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
    --              INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
    --         WHERE SS.ActionID = 7
    --            AND Ms.actionTaken = 7
    --            AND OAM.HiringStatusID = 2
    --            AND RST.StatusID <> 10
				--AND RM.CompanyID = @CompanyID
				--AND RM.ClientID = @ClientID
				--AND	EPSD.EmploymentProjectStatusMasterID IS NOT NULL AND (EPSD.EmploymentProjectStatusMasterID NOT IN(13) )
				--				AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) 
				--	between @StartDate AND @EndDate	
				--AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				

--	--Active Head Count            
             SELECT @activeHeadCount = COUNT(S.SelectionID)
             FROM dbo.OfferAcceptedMaster OAM WITH (NOLOCK)
				  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON MS.MultipleSelectionID= OAT.MultipleSelectionID
				  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID                  
                  INNER JOIN dbo.Selection AS S WITH (NOLOCK) ON S.SelectionID= SS.SelectionID				
                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                  INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                  LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                  LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID --Change made by Nehal
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOTxn.EmploymentOATXNID = E.EmploymentOATXNID
                  LEFT OUTER JOIN
					 (
						 SELECT EmploymentOATXNID,
								EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
						 FROM EmploymentEnd
					 ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
					AND enddate.destrank = 1
                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
            WHERE SS.ActionID = 7
				AND MS.ActionTaken = 7
                AND OAM.HiringStatusID = 2
                AND EPSD.EmploymentProjectStatusMasterID IN(1, 10, 11)
				AND RM.CompanyID = @CompanyID
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
				AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE)
	 
	 
--	 -- Total Terminated
             
--             SELECT @TotalTerminated = COUNT(1)
--             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
--                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
--                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
--                                                                   AND MS.ActionTaken = 7
--                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
--                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID
--                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
--                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
--                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
--                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
--                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
--                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
--                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
--                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID
--                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
--                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
--                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
--                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager
--                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN
--             (
--                 SELECT EmploymentOATXNID,
--                        EmploymentExpectedEndDate AS EEDate,
--                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
--                 FROM EmploymentEnd WITH (NOLOCK)
--             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
--                          AND enddate.destrank = 1
--                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
--                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
--                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
--             WHERE EPSD.EmploymentProjectStatusMasterID IN(8)
--                AND RST.StatusID <> 10
--                AND RM.CompanyID = @CompanyID
--                AND RM.ClientID = @ClientID
--				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
--				AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), OAM.OfferAcceptedEndDate) BETWEEN @StartDate AND @EndDate
             
---- Total Contractor Resignation Candidates
            
--             SELECT @TotalContractorResignation = COUNT(1)
--             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
--                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
--                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
--                                                                   AND MS.ActionTaken = 7
--                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
--                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID
--                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
--                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
--                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
--                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
--                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
--                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
--                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
--                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID
--                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
--                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
--                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
--                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager
--                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN
--             (
--                 SELECT EmploymentOATXNID,
--                        EmploymentExpectedEndDate AS EEDate,
--                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
--                 FROM EmploymentEnd WITH (NOLOCK)
--             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
--                          AND enddate.destrank = 1
--                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
--                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
--                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
--             WHERE EPSD.EmploymentProjectStatusMasterID IN(6)
--				AND RST.StatusID <> 10
--				AND RM.CompanyID = @CompanyID
--                AND RM.ClientID = @ClientID
--				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
--				AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate


--  --Total Converted To Perm
--             SELECT @TotConvertToPerm = COUNT(0)
--             FROM dbo.Selection AS S WITH (NOLOCK)
--                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
--                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
--                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
--                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
--                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
--                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
--                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
--                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
--                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
--                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
--                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
--                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
--             WHERE SS.ActionID = 7
--                AND EPSD.EmploymentProjectStatusMasterID = 9
--                AND Ms.actionTaken = 7
--                AND OAM.HiringStatusID = 2
--                AND RM.CompanyID = @CompanyID
--                AND RM.ClientID = @ClientID
--				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
--				AND  OAM.OfferAcceptedEndDate BETWEEN @StartDate AND @EndDate


----Total Direct Hired Count
--             SELECT @TotDirectHired = COUNT(0)
--             FROM dbo.Selection AS S WITH (NOLOCK)
--                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
--                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
--                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
--                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
--                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
--                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
--                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
--                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
--                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
--                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
--                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
--                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
--             WHERE SS.ActionID = 7
--                AND OAM.ContractTypeID = 7
--                AND Ms.actionTaken = 7
--                AND EPSD.EmploymentProjectStatusMasterID IN(11)
--                AND OAM.HiringStatusID = 2
--                AND RST.StatusID <> 10
--				AND RM.CompanyID = @CompanyID
--				AND RM.ClientID = @ClientID
--				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
--				AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
  
  
--  --Total Contingent Hired Count
--             SELECT @TotContingentHired = COUNT(0)
--             FROM dbo.Selection AS S WITH (NOLOCK)
--                  INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
--                  INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
--                  INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
--                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
--                  INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
--                  INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
--                  INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
--                  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
--                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
--                  LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
--                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
--                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
--             WHERE SS.ActionID = 7
--                AND EPSD.EmploymentProjectStatusMasterID IN(1)
--                AND Ms.actionTaken = 7
--                AND OAM.HiringStatusID = 2
--                AND RST.StatusID <> 10
--				AND RM.CompanyID = @CompanyID
--				AND RM.ClientID = @ClientID
--				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
--				AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate

---- Beginning of Total Assignment Completed Count (i.e. Employees where EPSM.EPSMID = 3 -- Project completed)
             
--             SELECT @TotalAssignmentCompletedCount = COUNT(SS.CandidateID)
--             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
--                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
--                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
--                                                                   AND MS.ActionTaken = 7
--                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
--                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID
--                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
--                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
--                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
--                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
--                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
--                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
--                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
--                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID
--                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
--                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
--                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
--                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager
--                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN
--             (
--                 SELECT EmploymentOATXNID,
--                        EmploymentExpectedEndDate AS EEDate,
--                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
--                 FROM EmploymentEnd WITH (NOLOCK)
--             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
--                          AND enddate.destrank = 1
--                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
--                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
--                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
--             WHERE EPSD.EmploymentProjectStatusMasterID IN(3)
--                AND RST.StatusID <> 10
--				AND RM.CompanyID = @CompanyID
--				AND RM.ClientID = @ClientID
--				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
--				AND (((CAST(ISNULL(EmploymentStartDate, OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE))
--					AND (CAST(ISNULL(EEDate, ISNULL(e.ModifiedDate, OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))

-- --Total Concluded Candidates Count
--             SELECT @TotConcluded = COUNT(1)
--             FROM EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK)
--                  INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) ON oTxn.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
--                  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.MultipleSelectionID = oTxn.MultipleSelectionID
--                                                                   AND MS.ActionTaken = 7
--                  INNER JOIN Selection SS WITH (NOLOCK) ON SS.SelectionID = MS.SelectionID
--                  INNER JOIN SingleSelection SLS WITH (NOLOCK) ON SLS.SelectionID = SS.SelectionID
--                  INNER JOIN ActionMaster ATM WITH (NOLOCK) ON SLS.ActionID = ATM.ActionID
--                  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = SS.CandidateID
--                  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SS.RequirementID
--                  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
--                  INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
--                  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = oTxn.OfferAcceptedID
--                  INNER JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
--                  INNER JOIN ClientMaster CLI WITH (NOLOCK) ON CLI.ClientID = RM.ClientID
--                  LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) ON RVM.RequirementID = RM.RequirementID
--                  LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) ON CCT.ClientContactTxnID = RVM.ClientContactTxnID
--                  LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
--                  LEFT OUTER JOIN UserMaster AM WITH (NOLOCK) ON AM.UserID = RUT.AccountManager
--                  INNER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN
--             (
--                 SELECT EmploymentOATXNID,
--                        EmploymentExpectedEndDate AS EEDate,
--                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
--                 FROM EmploymentEnd WITH (NOLOCK)
--             ) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
--                          AND enddate.destrank = 1
--                  INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
--                  LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
--                  INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
--                  INNER JOIN @tmpLocation tt ON tt.LocationID = ReqLocation.StateID
--             WHERE EPSD.EmploymentProjectStatusMasterID NOT IN(1, 9, 11, 12)
--				AND RST.StatusID <> 10
--                AND RM.CompanyID = @CompanyID
--                AND RM.ClientID = @ClientID
--				AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
--				AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate
				



				 SELECT     @TotalAssignmentCompletedCount AS TotalAssignmentCompletedCount,
						@activeHeadCount AS ActiveHeadCount,
						@TotHired AS TotHired,
						@TotContingentHired AS TotContingentHired,
						@TotDirectHired AS TotDirectHired,
						@TotConcluded AS TotConcluded,
						@TotConvertToPerm AS TotConvertedToPerm,
						@TotalTerminated AS TotalTerminated,
						@TotalContractorResignation AS TotalContractorResignation,
						@TotNotHired AS TotNotHired,
						OverallRetentionRate=CASE WHEN @TotHired>0 THEN
								CONVERT(DECIMAL(9,2), CONVERT(DECIMAL(9,2),(@TotHired-(@TotalContractorResignation+@TotConcluded)))/@TotHired*100)
							ELSE
								0.0
							END
			
			       
					SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

