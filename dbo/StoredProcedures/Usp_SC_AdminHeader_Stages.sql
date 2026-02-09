

CREATE PROCEDURE [Usp_SC_AdminHeader_Stages]
/*
Author		: Haresh Kyada
Created On	: 03/07/2022
Description	: AdminHeader Submissions details traditional staffing...............
Parameters	: 
EXEC  [dbo].[Usp_SC_AdminHeader_Stages]
		@PageNo = 1,
		@PageSize = 50,
		@ClientID = 5,
		@ActionID = 4,
		@RequirementID =0,
		@LocationID = NULL,
		@StartDate  = NULL,
		@EndDate  = NULL,
		@CompanyID =0,
		@OrderBy  = 'RequirementID',
		@SortBy  = 0 ,--Asc=0 ,desc=1,
		@SearchText =NULL,
		@FilterText =NULL

*/
	-- Add the parameters for the stored procedure here
@PageNo INT= 1,
@PageSize INT= 50,
@ClientID INT= 0,
@ActionID INT= 3,
@RequirementID INT=0,
@LocationID VARCHAR(100)= NULL,
@StartDate DATETIME = NULL,
@EndDate DATETIME = NULL,
@CompanyID INT=0,
@OrderBy VARCHAR(50)   = 'RequirementID',
@SortBy BIT = 0 ,--Asc=0 ,desc=1,
@SearchText VARCHAR(250)=NULL,
@FilterText VARCHAR(250)=NULL
AS
 BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @PageSize IS NULL
                 BEGIN
                     SET @PageSize = 50;
                 END;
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
            
			-----------   Hired Candidate List. Hired Status = 2
		   ;WITH CTE AS(SELECT DISTINCT              
				MS.MultipleSelectionID,
                    CMs.ClientName,                                        
                    VendorManager=ISNULL(cct.ClientContactName, '--'),
                    ContactNumber=ISNULL(cct.ContactNumber, ''),
                    RM.RequirementCode,
                    RM.RequirementID,
                    JTM.JobTitleText,
                    CM.CandidateID,
                    CandidateName=ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), cm.Email),
                    CM.Email,
                    CM.Home,
                    CM.Mobile,
                    CM.Fax,
                    CM.Work,
                    CM.WorkExt,
                    ms.ActionTakenDate,
                    SubmittedBy = SubUM.DisplayUserName,   
                    CurrentAction=am.ActionName,
                    SubmissionStatus = CASE WHEN @ActionID=3 THEN  
						CASE WHEN SM.SubmissionStatus = 1 THEN 'Pending' ELSE 'Submitted' END 
						WHEN @ACtionID=4 THEN 'Shortlisted'
						WHEN @ACtionID=5 THEN IRM.InterviewResultText
						END,
                    AccountManager=ActM.DisplayUserName,
                    Location=CandidateAddress.BaseAddress,
					RM.ClientJobCode,
					HigingManager.HiringManagers,
					HigingManager.HiringManagerLocations,
					HigingManager.HiringManagerDepartments,
					RequirementLocation = JobAddress.BaseAddress,
					ProjectStartDate=NULL,
					SupportProvider=SP.CompanyName
             FROM MultipleSelection MS WITH (NOLOCK)
                INNER JOIN SingleSelection SS WITH (NOLOCK) ON ss.SelectionID = Ms.SelectionID
                INNER JOIN Selection S WITH (NOLOCK) ON S.SelectionID = Ms.SelectionID
				INNER JOIN ActionMaster AM WITH (NOLOCK) ON SS.ActionID = AM.ActionID
				LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=S.SelectionID AND subMS.ActionTaken=3
				LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID                                    
                LEFT JOIN SubmissionTxn AS ST WITH (NOLOCK) ON ST.MultipleSelectionID = MS.MultipleSelectionID
                LEFT JOIN SubmissionMaster AS SM WITH (NOLOCK) ON SM.SubmissionID = ST.SubmissionID
                --interview
				LEFT JOIN InterviewTxn IT WITh(NOLOCK) ON IT.MultipleSelectionID = MS.MultipleSelectionID
				LEFT JOIN InterviewMaster IM WITH(NOLOCk) ON IM.InterviewID = IT.InterviewID
				LEFT JOIN InterviewResultMaster IRM WITH(NOLOCk) ON IRM.InterviewResultID = IM.InterviewResultID

				INNER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
				INNER JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = CM.CompanyID
                INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID
                INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RM.RequirementID = RST.RequirementID
                INNER JOIN JobTitleMaster JTM WITH (NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
                INNER JOIN ClientMaster CMs WITH (NOLOCK) ON cms.ClientID = RM.ClientID
                LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) ON Rvm.RequirementID = RM.RequirementID
                LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) ON cct.ClientContactTxnID = rvm.ClientContactTxnID                
                LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = RUt.AccountManager
                INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = Ms.UserID               
			    LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = CM.CandidateID				  
				LEFT JOIN Beta_vw_AddressDetail CandidateAddress WITH(NOLOCK) ON CandidateAddress.AddressID=CCTX.AddressID
				LEFT JOIN RequirementLocation RL WITH (NOLOCK) ON RL.RequirementID = RM.RequirementID				  
				LEFT JOIN Beta_vw_AddressDetail JobAddress WITH (NOLOCK) ON JobAddress.AddressID= RL.AddressID 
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
             WHERE ((@ActionID=0 AND 1=1)
						OR ( @ActionID=3 AND SM.SubmissionStatus = 2  AND SS.ActionID = 3 AND Ms.ActionTaken = 3)
						OR ( @ActionID=4 AND SS.ActionID = 4 AND Ms.ActionTaken = 4)
						OR ( @ActionID=5 AND SS.ActionID = 5 AND Ms.ActionTaken = 5)
					)
					AND RST.StatusID <> 10
					AND RM.ClientID = @ClientID 
					AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
					--AND ((@Value='""' AND 1=1)
					--	OR (@Value<>'""' AND @Condition=2 AND @ColumnName='JobTitleText' AND Contains(JTM.JobTitleText,@value))
					--	OR (@Value<>'""' AND @Condition=2 AND @ColumnName='RequirementCode' AND Contains(Rm.RequirementCode ,@value))
					
					--	OR (@Value<>'""' AND @Condition=1 AND @ColumnName='JobTitleText' AND JTM.JobTitleText=@value)
					--	OR (@Value<>'""' AND @Condition=1 AND @ColumnName='RequirementCode' AND Rm.RequirementCode=@value)

					--	OR (@Value<>'""' AND @Condition=10 AND @ColumnName='JobTitleText' AND JTM.JobTitleText<>@value)
					--	OR (@Value<>'""' AND @Condition=10 AND @ColumnName='RequirementCode' AND Rm.RequirementCode<>@value)
					--)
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
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

