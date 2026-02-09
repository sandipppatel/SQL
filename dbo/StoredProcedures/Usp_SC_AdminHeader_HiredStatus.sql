
CREATE PROCEDURE [Usp_SC_AdminHeader_HiredStatus] 

/*
Author		: Haresh Kyada
Created On	: 03/10/2022
Description	: get the offer data based on param
Parameters	: 
		EXEC  [dbo].[Usp_SC_AdminHeader_HiredStatus]
			@PageNo = 1,
			@PageSize = 50,
			@ClientID = 5,
			@ActionID = 7,
			@RequirementID =0,
			@LocationID = NULL,
			@FlagStatus = 1,
			@StartDate = NULL,
			@EndDate = NULL,
			@CompanyID =0,
			@OrderBy = 'RequirementID',
			@SortBy = 0,--Asc=0 ,desc=1,
			@SearchText =NULL,
			@FilterText=NULL
*/

@PageNo INT= 1,
@PageSize INT= 50,
@ClientID INT= 0,
@ActionID INT= 3,
@RequirementID INT=0,
@LocationID VARCHAR(1000)= NULL,
@FlagStatus INT = 0,
@StartDate DATETIME = NULL,
@EndDate DATETIME = NULL,
@CompanyID INT=0,
@OrderBy VARCHAR(50)   = 'RequirementID',
@SortBy BIT = 0 ,--Asc=0 ,desc=1,
@SearchText VARCHAR(250)=NULL,
@FilterText VARCHAR(250)=NULL,
@DepartmentID INT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            DECLARE @tmpLocation TABLE(LocationID INT);			 
			DECLARE @tblCondition as table(id int,data varchar(50))
			DECLARE @Condition INT,@ColumnName varchar(50),@Value varchar(50)
			DECLARE @FirstRec INT,@CID INT = 0

			INSERT INTO @tblCondition (ID,data)
			SELECT id,data FROM dbo.split(@FilterText,'_') 
		
			SELECT @Condition=data FROM @tblCondition WHERE Id=2
			SELECT @ColumnName=data FROM @tblCondition  WHERE Id=1
			SELECT @Value=data FROM @tblCondition  WHERE Id=3

			--IF(@SearchText IS NULL)
			--	SET @SearchText=@Value
			IF(@Value IS NULL)
				BEGIN
					SET @Value='""'
				END
			SELECT @FirstRec = (@PageNo - 1) * @PageSize;
 
			IF @ClientID > 0
				BEGIN
					SELECT @CID = ISNULL(ClientID,-1) FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID 					
					SET @ClientID = @CID						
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
                    SELECT SM.StateID FROM dbo.Split(@LocationID, ',') a
					INNER JOIN statemaster sm WITH(NOLOCK)
						ON sm.statename=a.data
                END
            ELSE
                BEGIN
                    INSERT INTO @tmpLocation(LocationID)
					SELECT StateID FROM StateMAster WITH (NOLOCK)
                END
            IF @RequirementID IS NULL
				BEGIN
					SET @RequirementID=0
				END

			-----------Flag Status = 1				
			--IF @FlagStatus = 1 
			--	BEGIN
			--		SET @ContractTypeID = 2
			--	END
             ----------Select * from HiringStatusMaster
             -----------   Hired Candidate List. Hired Status = 2
		   ;WITH CTE AS(SELECT DISTINCT MS.MultipleSelectionID,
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
                    SubmittedBy = SubUM.DisplayUserName,   
                    am.ActionName AS CurrentAction,
                    SubmissionStatus = EPSM.EmploymentProjectStatusText,
                    CASE WHEN OAM.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent' END HireType,
					ISNULL(E.EmploymentStartDate,'') AS ProjectStartDate,
					CM.EmployeeSID,

					AccountManager=ActM.DisplayUserName,
                    Location=CandidateAddress.BaseAddress,
					RM.ClientJobCode,
					HigingManager.HiringManagers,
					HigingManager.HiringManagerLocations,
					HigingManager.HiringManagerDepartments,
					RequirementLocation = JobAddress.BaseAddress,					
					SupportProvider=SP.CompanyName

            FROM MultipleSelection MS WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID
                INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
				LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3
				LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID                                    
                INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
				INNER JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = CM.CompanyID
                INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID
                LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID
                LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID
                INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID
                LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID --LEFT JOIN  UserMaster RC WITH (NOLOCK) on RC.UserID=RUt.ResourceCoordinator
                LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager
                INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID
                INNER JOIN EmploymentOfferAcceptedTXN eOTxn WITH (NOLOCK) ON OAT.OfferAcceptedTXNID = eOTxn.OfferAcceptedTXNID
				INNER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = eOTxn.EmploymentOATXNID
				LEFT OUTER JOIN Employment E WITH (NOLOCK) ON eOTxn.EmploymentOATXNID = E.EmploymentOATXNID				  
				LEFT OUTER JOIN
					(
				      SELECT EmploymentOATXNID,
				             EmploymentExpectedEndDate AS EEDate,
				             ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
				      FROM EmploymentEnd WITH (NOLOCK)
					) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
                    AND enddate.destrank = 1
				LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
				LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID				  
				LEFT JOIN Beta_vw_AddressDetail CandidateAddress WITH(NOLOCK) ON CandidateAddress.AddressID=CCTX.AddressID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID				  
				inner JOIN Beta_vw_AddressDetail JobAddress WITH (NOLOCK) ON JobAddress.AddressID= RL.AddressID 
				LEFT JOIN @tmpLocation tt ON tt.LocationID = JobAddress.StateID
				LEFT JOIN (
					SELECT Row_Number()Over(partition by RHMT.RequirementID order by RequirementID DESC)RowNum
						,HiringManagers=CHMM.ClientHiringManagerName
						,RequirementID
						,HiringManagerLocations=HiringManagerAddress.BaseAddress
						,HiringManagerDepartments=DM.DepartmentName
					FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
						INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
						LEFT JOIN ClientHiringManagerContactTxn aCHMCT WITH (NOLOCK) ON aCHMCT.ClientHiringManagerID = CHMM.ClientHiringManagerID
						LEFT JOIN Beta_vw_AddressDetail HiringManagerAddress WITH (NOLOCK) ON HiringManagerAddress.AddressID= aCHMCT.AddressID 
						LEFT JOIN DepartmentMaster DM WITH (NOLOCK)ON DM.DepartmentID = CHMM.DepartmentID
					)HigingManager ON HigingManager.RequirementID=RM.RequirementID AND RowNum=1
				 WHERE 
					--((@StartDate IS NULL OR @EndDate IS NULL AND 1=1) OR (
					-- ((@Flag = 1 AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
					--AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))
					--OR 
					--	(@Flag = 0 AND  CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE)
					--	 AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE))
					--))) AND 
					RST.StatusID <> 10
					AND SS.ActionID = 7
					AND Ms.ActionTaken = 7	
					AND RM.ClientID = @ClientID
					AND ((@DepartmentID = 0 AND 1=1) OR (@DepartmentID > 0 AND RM.DepartmentID = @DepartmentID))
					AND ((@FlagStatus = 0 AND 1=1)--total offer
						OR(@FlagStatus=1 AND OAM.HiringStatusID = 2 
								AND CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) between @StartDate AND @EndDate	 
							)--Total Hired
						OR(@FlagStatus=2 AND  EPSD.EmploymentProjectStatusMasterID IN (1, 10, 11) 
								AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
									AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE) 
								)--Total Active Head Count
						--OR((@FlagStatus=3 AND @IsHeadCount=0 AND 1=1) OR (@FlagStatus=3 AND @IsHeadCount=1 AND EPSD.EmploymentProjectStatusMasterID IN (1)))--Total Active Head Count
						OR(@FlagStatus=4 AND OAM.HiringStatusID = 2 AND EPSD.EmploymentProjectStatusMasterID IN(1)
							AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
							)--Contingent Hired
						OR(@FlagStatus=5 AND OAM.HiringStatusID = 2 AND EPSD.EmploymentProjectStatusMasterID IN(1) 
								AND  OAM.OfferAcceptedEndDate BETWEEN @StartDate AND @EndDate
							)--Converted To Hire
						OR(@FlagStatus=6 AND OAM.HiringStatusID = 2 AND EPSD.EmploymentProjectStatusMasterID IN(11)
								AND ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) BETWEEN @StartDate AND @EndDate
							)--direct hired
						OR(@FlagStatus=7 AND EPSD.EmploymentProjectStatusMasterID NOT IN(1, 9, 11, 12)
							AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate
						)--total concluded
						OR(@FlagStatus=8 AND EPSD.EmploymentProjectStatusMasterID IN(8)
								AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), OAM.OfferAcceptedEndDate) BETWEEN @StartDate AND @EndDate
							)--total terminated
						OR(@FlagStatus=9 AND EPSD.EmploymentProjectStatusMasterID IN(6) 
								AND ISNULL(ISNULL(enddate.EEDate, E.ModifiedDate), E.CreatedDate) BETWEEN @StartDate AND @EndDate
							)--total Resigned							
						OR(@FlagStatus=10 AND EPSD.EmploymentProjectStatusMasterID IN(3) 
								AND (((CAST(ISNULL(EmploymentStartDate, OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE))
							AND (CAST(ISNULL(EEDate, ISNULL(e.ModifiedDate, OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))
							)--Total Assignments Completed
						)
					AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))					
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
			Offset @FirstRec rows
			FETCH NEXT @pageSize rows ONLY
			SET NOCOUNT OFF;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

