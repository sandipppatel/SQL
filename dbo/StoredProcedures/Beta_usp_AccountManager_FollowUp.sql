CREATE PROCEDURE [Beta_usp_AccountManager_FollowUp]
--	Author		: Haresh Kyada
--	Updated On	: 08-05-2019
--	Description : Retrive the Acount Manager Work details.
--	Parameteres	: Exec [Beta_usp_AccountManager_FollowUp] 1,50,66,null,null
@PageNo INT = 1
,@PageSize INT = 10
,@UserID INT = 0
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@OrderBy VARCHAR(50) = 'RequirementCode'
,@SortBy BIT = 0 --Asc=0 ,desc=1
,@CompanyID TINYINT=MULL
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @FilterBy INT=1,@RoleID INT=0

		SELECT @RoleID=RoleID FROM UserRoles WITH(NOLOCK) 
			WHERE UserID=@UserID AND CompanyID=@CompanyID AND RoleID=2 --AM Role
		IF @RoleID=2 
			BEGIN
				SET @FilterBy=2
			END


		IF @PageSize IS NULL
			SET @PageSize = 10

		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = DATEADD(MONTH, - 6, GETDATE())
			END

		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE()
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize;

		SELECT 
			CM.CandidateID
			,RM.RequirementID
			,EOAT.EmploymentOATXNID
			,E.EmploymentID

			,CandidateName=CONCAT(FirstName,' ',LastName) 
			,ConsultantAddress=CADD.BaseAddress
			
			,RequirementCode
			,WorkLocation=RADD.BaseAddress
			,ClientName
			,RequisitionDate=CONVERT(VARCHAR(12),RD.CreatedDate,101)
			,CCT.ClientContactName
			,JTM.JobTitleText
			,E.PayRate
			,ActualPayRate=CASE WHEN OAM.ContractTypeID IN (1,3,4) --For W2/W2orCorpToCorp/W2-ExhibitA
					THEN CAST(E.PayRate * 1.17 AS DECIMAL(10, 2))
				ELSE
					 CAST(E.PayRate AS DECIMAL(10, 2))
				END 
			,E.BillRate
			,ActualBillRate = CAST(E.BillRate - (
					E.BillRate * (
						ISNULL((
								SELECT SUM(CASE 
											WHEN CD1.DiscountPercentage > 1
												THEN CD1.DiscountPercentage / 100
											ELSE cd1.DiscountPercentage
											END) AS DiscountPercentage
								FROM ClientDiscount CD1 WITH (NOLOCK)
								WHERE cd1.ClientID = rm.ClientID
								), 0) / 100
						)
					) AS DECIMAL(10, 2))
			,PTM.PayRateTypeText
			,EmploymentStartDate=CONVERT(VARCHAR(12),E.EmploymentStartDate,101)

			,Recruiter = STUFF((
					SELECT ', ' + UM.DisplayUserName
					FROM UserMaster UM WITH (NOLOCK)
					INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON UM.UserID = RAT.UserID
					WHERE UM.IsActive = 1
						AND UM.RoleID = 8 --TR role, if req. assign to any other role, please include that role id
						AND RAT.IsRequirementAssignedActive = 1
						AND RAT.RequirementID = RM.RequirementID
					FOR XML PATH('')
					), 1, 1, '')		
			
			
			,HiringManager = STUFF((
					SELECT ',' + b.ClientHiringManagerName
					FROM RequirementHiringManagerTxn a WITH (NOLOCK)
						,ClientHiringManagerMaster b WITH (NOLOCK)
					WHERE a.RequirementID = RM.RequirementID
						AND a.ClientHiringManagerID = b.ClientHiringManagerID
					FOR XML PATH('')
					), 1, 1, '')
			
			
			,TotalCount=COUNT(0) OVER()
		FROM MultipleSelection MS WITH (NOLOCK)
		INNER JOIN Selection S WITH (NOLOCK) 
			ON S.SelectionID = MS.SelectionID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) 
			ON S.CandidateID = CM.CandidateID 
		LEFT JOIN CandidateContactTxn CCTxn WITH (NOLOCK) 
			ON CCTxn.CandidateID=CM.CandidateID
		LEFT JOIN vw_AddressDetail CADD WITH (NOLOCK) 
			ON CADD.AddressID=CCTxn.AddressID

		INNER JOIN RequirementMaster RM WITH (NOLOCK) 
			ON S.RequirementID = RM.RequirementID 
		INNER JOIN JobTitleMaster JTM WITH (NOLOCK) 
			ON RM.JobTitleID = JTM.JobTitleID
		INNER JOIN ClientMaster ClM WITH (NOLOCK) 
			ON RM.ClientID = ClM.ClientID
		LEFT JOIN RequirementLocation RL WITH (NOLOCK) 
			ON Rl.RequirementID=RM.RequirementID
		LEFT JOIN vw_AddressDetail RADD WITH (NOLOCK) 
			ON RADD.AddressID=RL.AddressID

		INNER JOIN RequirementDates RD WITH (NOLOCK) 
			ON RM.RequirementID = RD.RequirementID
		LEFT OUTER JOIN RequirementVMSManager RVM WITH (NOLOCK) 
			ON RVM.RequirementID = RM.RequirementID
		LEFT OUTER JOIN ClientContactTxn CCT WITH (NOLOCK) 
			ON CCT.ClientContactTxnID = RVM.ClientContactTxnID 

		INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) 
			ON MS.MultipleSelectionID = OAT.MultipleSelectionID 			
		INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) 
			ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
		INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) 
			ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
		INNER JOIN Employment E WITH (NOLOCK) 
			ON EOAT.EmploymentOATXNID = E.EmploymentOATXNID 
		INNER JOIN PayRateTypeMaster PTM WITH(NOLOCK)
			ON PTM.PayRateTypeID=E.PayRateTypeID
		LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK)
			ON RUT.RequirementID = RM.RequirementID
		WHERE MS.CompanyID=@CompanyID 
			AND OAM.HiringStatusID <> 3  
			AND MS.ActionTaken = 7 
			AND CONVERT(VARCHAR(6), MS.ActionTakenDate, 12) >= CONVERT(VARCHAR(6), convert(DATE, @StartDate), 12)
			AND CONVERT(VARCHAR(6), MS.ActionTakenDate, 12) <= CONVERT(VARCHAR(6), convert(DATE, @EndDate), 12)

			AND ((@FilterBy = 2 and RUT.AccountManager =  case when (@UserID is null OR @UserID = 0) then RUT.AccountManager  else @UserID end )												
												OR 
												(@FilterBy=1 and ms.UserID = case when  (@UserID is null OR @UserID = 0)  then ms.UserID else @UserID end )
												OR
												(@FilterBy not in(1,2) and 1=1))


			--AND MS.UserID = (CASE WHEN (@UserID!=0 AND @UserID IS NOT NULL) THEN 
			--		@UserID 
			--	ELSE 
			--		Ms.UserID 
			--	END)
				
				
		ORDER BY CASE 
				WHEN @OrderBy = 'RequirementCode'
					AND @SortBy = 0
					THEN RM.RequirementCode
				END ASC
			,CASE 
				WHEN @OrderBy = 'RequirementCode'
					AND @SortBy = 1
					THEN RM.RequirementCode
				END DESC
			,CASE 
				WHEN @OrderBy = 'CandidateName'
					AND @SortBy = 0
					THEN CM.FirstName
				END ASC
			,CASE 
				WHEN @OrderBy = 'CandidateName'
					AND @SortBy = 1
					THEN CM.FirstName
				END DESC 
			,CASE 
				WHEN @OrderBy = 'client'
					AND @SortBy = 0
					THEN ClM.ClientName
				END ASC
			,CASE 
				WHEN @OrderBy = 'client'
					AND @SortBy = 1
					THEN ClM.ClientName
				END DESC 	
			,CASE 
				WHEN @OrderBy = 'CreatedDate'
					AND @SortBy = 0
					THEN RD.CreatedDate
				END ASC
			,CASE 
				WHEN @OrderBy = 'CreatedDate'
					AND @SortBy = 1
					THEN RD.CreatedDate
				END DESC
			
			,CASE 
				WHEN @OrderBy = 'StartDate'
					AND @SortBy = 0
					THEN E.EmploymentStartDate
				END ASC
			,CASE 
				WHEN @OrderBy = 'StartDate'
					AND @SortBy = 1
					THEN E.EmploymentStartDate
				END DESC
				 	
		 OFFSET @firstRecord Rows

		FETCH NEXT @pageSize ROWS ONLY;

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

