
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_ActiveHire_Hire_ByType] 
--===========================================================
--Author		: Haresh Kyada
--Updated On	: 01/05/2022
--Description	: get the hire by type count for employer program dashboard
--Parameters	: Exec [Usp_SC_AdminHeader_ActiveHire_Hire_ByType] NULL,'01/01/2021','12/31/2021',0,0,0
--===========================================================
 /*
 Srno.		UpdatedBy			UpdatedOn			Comment
 1.			Brijesh				09-June-2025		Replaced StatusID <> 7 with 10 (Pipeline)
 */
@LocationID VARCHAR(2000) = NULL,
@StartDate DATETIME=NULL,
@EndDate DATETIME= NULL,
@ClientID INT=0,
@RequirementID INT=0,
@DepartmentID INT=0,
@CompanyID INT=1
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             DECLARE @tmpLocation TABLE(LocationID INT);
			 IF @RequirementID IS NULL
				BEGIN
					SET @RequirementID=0
				END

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
                    SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a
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
			 
			 DECLARE @Hired INT = 0,
			         @DirectHired INT = 0,
					 @ContingentHired INT = 0
			 DECLARE @activeHeadCount INT= 0;
			 DECLARE @activeDirectHired INT= 0;
			 DECLARE @activeContingentHired INT= 0;
			 DECLARE @activeConvertToPerm INT= 0;
			 DECLARE @activeSelConversion INT= 0;
			 DECLARE @ConvertToPerm INT= 0;


--Active Head Count
            
            SELECT @activeHeadCount = COUNT(S.SelectionID)
            FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
				INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
				LEFT OUTER JOIN
					 (
						 SELECT EmploymentOATXNID,
								EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
						 FROM EmploymentEnd
					 ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                          AND enddate.destrank = 1
            WHERE  (EPSD.EmploymentProjectStatusMasterID IN(1,12) AND OAM.HiringStatusID = 2 AND SS.ActionID = 7
                AND Ms.ActionTaken = 7)				
				AND RST.StatusID <> 10
				AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
				AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE)
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
             
			 --Active Direct Hired
            SELECT @activeDirectHired = COUNT(S.SelectionID)
            FROM Selection S WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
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
                INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
			WHERE SS.ActionID = 7
                AND MS.ActionTaken = 7
                AND OAM.HiringStatusID = 2                   
                AND EPSD.EmploymentProjectStatusMasterID IN(11)                
				AND RST.StatusID <> 10
				AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
				AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE)
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
             --Active Contingent Hired
             
            SELECT @activeContingentHired = COUNT(S.SelectionID)
            FROM Selection S WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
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
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
            WHERE SS.ActionID = 7
				AND MS.ActionTaken = 7
                AND OAM.HiringStatusID = 2
                AND EPSD.EmploymentProjectStatusMasterID IN(1)
                AND RST.StatusID <> 10
				AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
				AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE)
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
			 --Active Convert To Perm
             
            SELECT @activeConvertToPerm = COUNT(S.SelectionID)
            FROM Selection S WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
                INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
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
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
				INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
            WHERE SS.ActionID = 7
				AND MS.ActionTaken = 7
                AND OAM.HiringStatusID = 2
                AND EPSD.EmploymentProjectStatusMasterID IN(9)
                AND RST.StatusID <> 10
				AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
				AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE)
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
			 
			 --Active Selected for Conversion
             
            SELECT @activeSelConversion = COUNT(S.SelectionID)
            FROM Selection S WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
				INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
				INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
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
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
             WHERE SS.ActionID = 7
                AND MS.ActionTaken = 7
                AND OAM.HiringStatusID = 2
                AND EPSD.EmploymentProjectStatusMasterID IN(12)
                AND RST.StatusID <> 10
				AND (CAST(ISNULL(EPSD.AnticipatedDate, ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate))) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(EPSD.AnticipatedDate, ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)))) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(EPSD.AnticipatedDate, ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)))) AS DATE))
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
             
			-- Hired
			SELECT @Hired = COUNT(0)
            FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				LEFT JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				LEFT JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				LEFT JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN
					(
					SELECT EmploymentOATXNID,
                        EmploymentExpectedEndDate AS EEDate,
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
					FROM EmploymentEnd
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                    AND enddate.destrank = 1
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
				LEFT OUTER JOIN
					(
					   SELECT CandidateID,
					           CreatedDate FROM (
						SELECT S.CandidateID,
					           TCT.CreatedDate, ROW_NUMBER() OVER (PARTITION BY S.CandidateID ORDER BY TCT.CreatedDate desc) AS ROWNUM 
							 FROM TransferredCandidateTxn TCT WITH (NOLOCK)
					         INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID
					         INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID
							  GROUP BY S.CandidateID,TCT.CreatedDate
						) x WHERE ROWNUM = 1
					) TransferredReqDtl ON TransferredReqDtl.CandidateID = S.CandidateID
			WHERE SS.ActionID = 7
				AND Ms.actionTaken = 7
                AND OAM.HiringStatusID = 2	
				AND	EPSD.EmploymentProjectStatusMasterID IS NOT NULL AND (EPSD.EmploymentProjectStatusMasterID NOT IN(13) AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate
					OR (EPSD.EmploymentProjectStatusMasterID IN(13)  AND ISNULL(TransferredReqDtl.CreatedDate,ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) BETWEEN @StartDate AND @EndDate))
				AND RST.StatusID <> 10
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))

			--Datewise Direct Hired Count
            SELECT @DirectHired = COUNT(0)
            FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
                INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN
					(
					    SELECT EmploymentOATXNID,
					           EmploymentExpectedEndDate AS EEDate,
					           ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
					    FROM EmploymentEnd
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                    AND enddate.destrank = 1
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
			WHERE SS.ActionID = 7
				AND Ms.actionTaken = 7
				AND EPSD.EmploymentProjectStatusMasterID IN(11)
                AND OAM.HiringStatusID = 2
                AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
				AND RST.StatusID <> 10
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
			 
			--Datewise Contingent Hired Count
            SELECT @ContingentHired = COUNT(0)
            FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN
					(
					    SELECT EmploymentOATXNID,
					           EmploymentExpectedEndDate AS EEDate,
					           ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
					    FROM EmploymentEnd
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                    AND enddate.destrank = 1
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
			WHERE SS.ActionID = 7
				AND Ms.actionTaken = 7
				AND EPSD.EmploymentProjectStatusMasterID IN(1)
				AND OAM.HiringStatusID = 2
				AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
				AND RST.StatusID <> 10
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
				
			--Datewise Converted To Perm
            SELECT @ConvertToPerm = COUNT(0)
            FROM dbo.Selection AS S WITH (NOLOCK)
				INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN
					(
						 SELECT EmploymentOATXNID,
								EmploymentExpectedEndDate AS EEDate,
								ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
						 FROM EmploymentEnd WITH (NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					AND enddate.destrank = 1
                LEFT OUTER JOIN EmploymentProjectStatusMaster EmS WITH (NOLOCK) ON EmS.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
                INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
				INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
			WHERE SS.ActionID = 7
				AND EPSD.EmploymentProjectStatusMasterID = 9
				AND Ms.actionTaken = 7
				AND OAM.HiringStatusID = 2
				AND (ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)
				AND RST.StatusID <> 10
				AND RM.ClientID = @ClientID
				AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
				AND ((@RequirementID = 0 AND 1 = 1)OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
             
			 
			 select @activeHeadCount AS ActiveHeadCount,
                    @activeDirectHired AS ActiveDirectHired,
                    @activeContingentHired AS ActiveContingentHired,
                    @activeConvertToPerm AS ActiveConvertToPerm,
                    @activeSelConversion AS ActiveSelectedForConversion,
					@Hired AS Hired,
					@DirectHired AS DirectHired,
                    @ContingentHired AS ContingentHired,
                    @ConvertToPerm AS ConvertedToPerm;
				
					
                    
					SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

