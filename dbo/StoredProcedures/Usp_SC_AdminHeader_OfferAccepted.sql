
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_OfferAccepted]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 22/02/2022
-- Description:	Get the all hired consultants details
	/*	
	EXEC Usp_SC_AdminHeader_OfferAccepted
		@PageNo = 1,
		@PageSize = 20,
		@ClientID = 5,
		@RequirementID = 0,
		@DepartmentID = 0,
		@StartDate = '03/31/2019',
		@EndDate = '03/12/2022',
		@LocationID = NULL,
		@CompanyID = 1,
		@OrderBy = 'RequirementCode',
		@SortBy  = 0 --Asc=0 ,desc=1
		,@HiringStatusID =2
		,@Flag=2
		,@ContractTypeID =0
		,@SearchText='""'
		,@FilterText =NULL
	*/
 /*
 Srno.		UpdatedBy			UpdatedOn			Comment
 1.			Brijesh				09-June-2025		Replaced StatusID <> 7 with 10 (Pipeline)
 */
-- =============================================	
@PageNo INT= 1,
@PageSize INT= 20,
@ClientID INT= 0,
@RequirementID INT= 0,
@DepartmentID INT= 0,
@StartDate DATETIME= NULL,
@EndDate DATETIME= NULL,
@LocationID VARCHAR(2000)= NULL,
@CompanyID INT= 0,
@OrderBy VARCHAR(20) = 'RequirementCode',
@SortBy BIT = 0 --Asc=0 ,desc=1
,@HiringStatusID INT=2
,@Flag int=0
,@ContractTypeID int=0
,@SearchText VARCHAR(150)='""'
,@FilterText VARCHAR(250)=NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @tmpLocation TABLE(LocationID INT);
		DECLARE @firstRecord INT;		
		
		DECLARE @tblCondition as table(id int,data varchar(50))
		DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)

		INSERT INTO @tblCondition (ID,data)
		SELECT id,data FROM dbo.split(@FilterText,'_') 
		
		SELECT @Condition=data FROM @tblCondition WHERE Id=2
		SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1
		SELECT @Value=data FROM @tblCondition  WHERE Id=3
				
		IF (@SearchText is null)
			BEGIN
				SET @SearchText='""'
			END
		IF(@Value IS NULL)
			BEGIN
				SET @Value='""'
			END
		ELSE
			BEGIN
				SET @Value='"'+@value+'"'
			END

		IF @PageSize IS NULL
			BEGIN
				SET @PageSize = 20;
            END;
		SET @firstRecord = (@PageNo - 1) * @PageSize;
		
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
				SELECT SM.StateID FROM dbo.Udf_SC_Split(@LocationID, ',') a
				INNER JOIN statemaster sm WITH(NOLOCK)
					ON sm.statename=a.data
            END
		ELSE
			BEGIN
				INSERT INTO @tmpLocation(LocationID)
				SELECT StateID FROM StateMAster WITH (NOLOCK)
			END
            

		
					 	
				;WITH CTE AS(
					SELECT       DISTINCT              MS.MultipleSelectionID,
                    CMs.ClientName,
                    ISNULL(cct.ClientContactName, '--') AS VendorManager,
                    ISNULL(cct.ContactNumber, '') AS ContactNumber,
                    RM.RequirementCode,
                    RM.RequirementID,
                    JTM.JobTitleText,
                    CM.CandidateID,
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email) AS CandidateName,
                    CM.Email,
                    CM.Home,
                    CM.Mobile,
                    CM.Fax,
                    CM.Work,
                    CM.WorkExt,
                    ms.ActionTakenDate				,
                    --,UM.DisplayUserName as SubmittedBy -commented by nehal	
                     SubmittedBy = SubUM.DisplayUserName,   
                    am.ActionName AS CurrentAction,
                    SubmissionStatus = EPSM.EmploymentProjectStatusText,
                    ActM.DisplayUserName AS AccountManager,
                    RLoc.BaseAddress AS Location,
						CASE WHEN OAM.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent' END HireType,
						RM.ClientJobCode,
						HiringManagers = STUFF
					(
						(
							SELECT CONCAT('; ', CHMM.ClientHiringManagerName)
							FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
								INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
							WHERE RM.RequirementID = RHMT.RequirementID
							FOR XML PATH('')
						)
						, 1, 1, ''
					),
						HiringManagerLocations = STUFF
						(
							(
								SELECT 
									CASE
										WHEN EXISTS
										(
											SELECT 1
											FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)
												LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID
												LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID
												LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID
												LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID
												LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID
											WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID
										)
										THEN '; ' +
										(
											SELECT ISNULL(NULLIF(CONCAT(CHCM.CityName, ' ', NULLIF(CONCAT(CHSM.StateShortName, ''), '')), ' '), '--')
											FROM ClientHiringManagerMaster aCHMM WITH (NOLOCK)
												LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMM.ClientHiringManagerID = aCHMCT.ClientHiringManagerID
												LEFT JOIN AddressMaster aCHADM WITH (NOLOCK) ON aCHADM.AddressID = aCHMCT.AddressID
												LEFT JOIN ZIPCodeMaster aCHZM WITH (NOLOCK) ON aCHZM.ZIPCodeID = aCHADM.ZIPCodeID
												LEFT JOIN CityMaster aCHCM WITH (NOLOCK) ON aCHCM.CityID = aCHZM.CityID
												LEFT JOIN StateMaster aCHSM WITH (NOLOCK) ON aCHSM.StateID = aCHCM.StateID
											WHERE aCHMM.ClientHiringManagerID = CHMM.ClientHiringManagerID
										)
										ELSE CONCAT('; ', '--')
									END
								FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
									INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
									LEFT JOIN ClientHiringManagerContactTxn CHMCT WITH (NOLOCK) ON CHMM.ClientHiringManagerID = CHMCT.ClientHiringManagerID
									LEFT JOIN AddressMaster CHADM WITH (NOLOCK) ON CHADM.AddressID = CHMCT.AddressID
									LEFT JOIN ZIPCodeMaster CHZM WITH (NOLOCK) ON CHZM.ZIPCodeID = CHADM.ZIPCodeID
									LEFT JOIN CityMaster CHCM WITH (NOLOCK) ON CHCM.CityID = CHZM.CityID
									LEFT JOIN StateMaster CHSM WITH (NOLOCK) ON CHSM.StateID = CHCM.StateID
								WHERE RM.RequirementID = RHMT.RequirementID
								FOR XML PATH('')
							)
                , 1, 1, ''
					),
					HiringManagerDepartments = STUFF
					(
						(
							SELECT 
								CASE
									WHEN EXISTS
									(
										SELECT 1
										FROM DepartmentMaster DM WITH (NOLOCK)
										WHERE DM.DepartmentID = CHMM.DepartmentID
									)
									THEN '; ' + 
									(
										SELECT DM.DepartmentName
										FROM DepartmentMaster DM WITH (NOLOCK)
										WHERE DM.DepartmentID = CHMM.DepartmentID
									)
									ELSE CONCAT('; ', '--')
								END
							FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
								INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
							WHERE RM.RequirementID = RHMT.RequirementID
							FOR XML PATH('')
						)
						, 1, 1, ''
					),
				RequirementLocation = RLoc.BaseAddress 
				,ISNULL(E.EmploymentStartDate,ISNULL(OAM.OfferAcceptedStartDate, '')) AS ProjectStartDate,
			    CM.EmployeeSID
						FROM dbo.Selection AS S WITH (NOLOCK)
								INNER JOIN dbo.SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				INNER JOIN dbo.MultipleSelection AS MS WITH (NOLOCK) ON S.SelectionID = MS.SelectionID
				INNER JOIN DBO.RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
				INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
				INNER JOIN dbo.OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
				INNER JOIN dbo.OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
				INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
				INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOATXN.EmploymentOATXNID
				LEFT OUTER JOIN( SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID 
					ORDER BY ModifiedDate DESC) destrank
                FROM EmploymentEnd WITH(NOLOCK)
				) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
					AND enddate.destrank = 1
				INNER JOIN RequirementLocation AS ReqLocation WITH (NOLOCK) ON ReqLocation.RequirementID = RM.RequirementID
			    INNER JOIN vw_SC_AddressDetail RLoc WITH (NOLOCK) ON RLoc.AddressID = ReqLocation.AddressID
                INNER JOIN @tmpLocation tt ON tt.LocationID = RLoc.StateID
					
					
					LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3
						LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID  
						INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID
				INNER JOIN ClientMaster CMs WITH(NOLOCK) ON CMs.ClientID=RM.ClientID
						INNER JOIN JobTitleMAster JTM WITH(NOLOCK) ON JTM.JobtitleID=RM.JobTitleID
		  			    LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID
		                LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID
					
						LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
		    			LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager
					
					
					LEFT OUTER JOIN ( SELECT RM1.RequirementID,RM1.RequirementCode,S.CandidateID,TCT.CreatedDate
							FROM TransferredCandidateTxn TCT WITH (NOLOCK)
								INNER JOIN MultipleSelection MS1 WITH (NOLOCK) ON TCT.OldMultipleSelectionID = MS1.MultipleSelectionID
								INNER JOIN Selection S WITH (NOLOCK) ON MS1.SelectionID = S.SelectionID
								INNER JOIN RequirementMaster RM1 WITH (NOLOCK) ON S.RequirementID = RM1.RequirementID
						) TransferredReqDtl ON TransferredReqDtl.RequirementID = S.RequirementID
							AND TransferredReqDtl.CandidateID = CM.CandidateID
					
					
					left JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSM.EmploymentProjectStatusMasterID = EPSD.EmploymentProjectStatusMasterID
						
					
					
					WHERE SS.ActionID = 7
						AND Ms.actionTaken = 7
						AND OAM.HiringStatusID = @HiringStatusID

						AND  
						--Offer accepeted
						(@Flag=4  
							AND ((EPSD.EmploymentProjectStatusMasterID = 17 AND ISNULL(ISNULL(ISNULL(TransferredReqDtl.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)
							OR (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))
							AND EPSD.EmploymentProjectStatusMasterID IN (1,15,17)
						--direct hired
						OR (@Flag=1 
							AND OAM.ContractTypeID NOT IN(7)
							AND EPSD.EmploymentProjectStatusMasterID IN(1,17)
							AND ((EPSD.EmploymentProjectStatusMasterID = 17 AND ISNULL(ISNULL(ISNULL(TransferredReqDtl.CreatedDate, enddate.EEDate), E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate)
							OR (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate))
							)
						--convert to hire
						OR (@Flag=3 
							AND EPSD.EmploymentProjectStatusMasterID IN(9,14)
							AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate
							)
						--direct hire
						OR( @Flag=2 
							AND OAM.ContractTypeID = 7
							AND EPSD.EmploymentProjectStatusMasterID IN(15)
							AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate
							)
						-- Onboarding 
						OR( @Flag=5
								AND OAM.HiringStatusID = @HiringStatusID
								AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)  between @StartDate AND @EndDate
							)
						)
                


						AND RST.StatusID <> 10
						AND RM.ClientID = @ClientID 	
						AND ((@DepartmentID = 0 AND 1 = 1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))							
						AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
						AND ((@SearchText='""' AND 1=1)
							OR (@SearchText<>'""' AND Contains(RM.RequirementCode,@SearchText) AND Contains(JTM.JobTitleText,@SearchText)))
						--for filtrabl grid option
						AND ((@Value='""' AND 1=1)
							OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))
							OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))
					
							OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)
							OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)

							OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)
							OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value)
						)
				)

			SELECT COUNT(0) OVER() AS TotalCount,* FROM CTE
			 ORDER BY   CASE 
				WHEN @OrderBy = 'RequirementCode'
					AND @SortBy = 0
					THEN RequirementCode
				END ASC
			,CASE 
				WHEN @OrderBy = 'RequirementCode'
					AND @SortBy = 1
					THEN RequirementCode
				END DESC 
			 ,CASE 
				WHEN @OrderBy = 'ClientJobCode'
					AND @SortBy = 0
					THEN ClientJobCode
				END ASC
			,CASE 
				WHEN @OrderBy = 'ClientJobCode'
					AND @SortBy = 1
					THEN ClientJobCode
				END DESC 
				
			,CASE 
				WHEN @OrderBy = 'JobTitleText'
					AND @SortBy = 0
					THEN JobTitleText
				END ASC
			,CASE 
				WHEN @OrderBy = 'JobTitleText'
					AND @SortBy = 1
					THEN JobTitleText
				END DESC 

			,CASE 
				WHEN @OrderBy = 'Location'
					AND @SortBy = 0
					THEN RequirementLocation
				END ASC
			,CASE 
				WHEN @OrderBy = 'Location'
					AND @SortBy = 1
					THEN RequirementLocation
				END DESC 
			,CASE 
				WHEN @OrderBy = 'HiringManagers'
					AND @SortBy = 0
					THEN HiringManagers
				END ASC
			,CASE 
				WHEN @OrderBy = 'HiringManagers'
					AND @SortBy = 1
					THEN HiringManagers
				END DESC 
			,CASE 
				WHEN @OrderBy = 'HiringManagerDepartments'
					AND @SortBy = 0
					THEN HiringManagerDepartments
				END ASC
			,CASE 
				WHEN @OrderBy = 'HiringManagerDepartments'
					AND @SortBy = 1
					THEN HiringManagerDepartments
				END DESC 
			,CASE 
				WHEN @OrderBy = 'HiringManagerLocations'
					AND @SortBy = 0
					THEN HiringManagerLocations
				END ASC
			,CASE 
				WHEN @OrderBy = 'HiringManagerLocations'
					AND @SortBy = 1
					THEN HiringManagerLocations
				END DESC 
			,CASE 
				WHEN @OrderBy = 'ContactNumber'
					AND @SortBy = 0
					THEN ContactNumber
				END ASC
			,CASE 
				WHEN @OrderBy = 'ContactNumber'
					AND @SortBy = 1
					THEN ContactNumber
				END DESC
			,CASE 
				WHEN @OrderBy = 'ActionTakenDate'
					AND @SortBy = 0
					THEN ActionTakenDate
				END ASC
			,CASE 
				WHEN @OrderBy = 'ActionTakenDate'
					AND @SortBy = 1
					THEN ActionTakenDate
				END DESC
			,CASE 
				WHEN @OrderBy = 'CurrentAction'
					AND @SortBy = 0
					THEN CurrentAction
				END ASC
			,CASE 
				WHEN @OrderBy = 'CurrentAction'
					AND @SortBy = 1
					THEN CurrentAction
				END DESC
			,CASE 
				WHEN @OrderBy = 'SubmissionStatus'
					AND @SortBy = 0
					THEN SubmissionStatus
				END ASC
			,CASE 
				WHEN @OrderBy = 'SubmissionStatus'
					AND @SortBy = 1
					THEN SubmissionStatus
				END DESC
			,CASE 
				WHEN @OrderBy = 'AccountManager'
					AND @SortBy = 0
					THEN AccountManager
				END ASC
			,CASE 
				WHEN @OrderBy = 'AccountManager'
					AND @SortBy = 1
					THEN AccountManager
				END DESC
			Offset @firstRecord rows
			FETCH NEXT @pageSize rows ONLY
            SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH

	SET NOCOUNT OFF;
END

GO

