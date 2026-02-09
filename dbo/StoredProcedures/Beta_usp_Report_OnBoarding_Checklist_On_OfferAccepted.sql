
CREATE PROCEDURE [Beta_usp_Report_OnBoarding_Checklist_On_OfferAccepted]
/*
Author: Haresh Kyada
Created On :06-29-2021
DECLARE 
*/
@PageNo          INT      = 1,
@PageSize        INT      = 20,
@StartDate DATETIME =NULL
,@EndDate DATETIME =NULL 
,@ClientIDs VARCHAR(4000)= 0
,@CompanyID TINYINT=0
,@LogInUserID INT
 AS
BEGIN
	BEGIN TRY		
		
			--DECLARE @cols AS NVARCHAR(MAX),
		--   @query  AS NVARCHAR(MAX);

		
		DECLARE @firstRecord INT;
			 DECLARE @Inhouse INT =0
				DECLARE @InHouseClientID INT=110
		
				SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
					inner join UserPermission UM WITH(NOLOCK)
						ON UM.PermissionID=P.PermissionID 
				WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

			 DECLARE @IsClient INT=0
             IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
				BEGIN
					SET	@IsClient = 1;
				END            
			 IF @PageSize IS NULL
                 SET @PageSize = 20;
             SET @firstRecord = (@pageNo - 1) * @pageSize;


        IF (@ClientIDs IS NOT NULL OR @ClientIDs <> '' OR @ClientIDs<>'""')
			BEGIN
				SET	@IsClient = 1;
			END
        IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(month, -6, GETDATE());
			END;
        IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE();
			END;  

		SELECT 
			--COUNT(1) OVER() AS TotalCount
			--,RM.RequirementID
			--,S.CandidateID
			--,S.SelectionID
			--,isnull(cand.FirstName, '')+' '+isnull(cand.LastName, '') AS CandidateName
			--,RM.RequirementCode
			--,DM.DepartmentName
			--,RAD.BaseAddress
			--,CLM.ClientName
			--,CONVERT(VARCHAR(12),MS.ActionTakenDate,101) as ActionTakenDate
			--,OAM.OfferAcceptedID			
			--,OBCM.OnboardingCheckListName
   --         ,OCM.ClientID 
			--,CONVERT(VARCHAR(12),OCD.StartDate,101) as StartDate
			--,CONVERT(VARCHAR(12),OCD.EndDate,101) as EndDate            
			--,OnboardingChecklistStatus=CASE WHEN OCD.StartDate IS NULL AND OCD.EndDate IS NULL THEN 'Not started'
			--		WHEN OCD.StartDate IS NOT NULL AND OCD.EndDate IS NULL THEN 'In Process'
			--		WHEN OCD.StartDate IS NOT NULL AND OCD.EndDate IS NOT NULL THEN 'Completed'
			--	END			
			--,OCM.DepartmentID
			--,OCM.ZipCodeID
			--,OCM.OnboardingCheckListClientMappingTxnID
			--,OCD.OfferAcceptedChecklistDateTxnID	
			--,OCD.OnboardingCheckListMasterID
			distinct
			COUNT(1) OVER() AS TotalCount
			,RM.RequirementID
			,S.CandidateID
			,S.SelectionID
			,isnull(cand.FirstName, '')+' '+isnull(cand.LastName, '') AS CandidateName
			,RM.RequirementCode
			,DM.DepartmentName
			,RAD.BaseAddress
			,CLM.ClientName
			,CONVERT(VARCHAR(12),MS.ActionTakenDate,101) as ActionTakenDate
			,OAM.OfferAcceptedID			
			
			,OCM.DepartmentID
			,OCM.ZipCodeID					
		FROM Selection S WITH (NOLOCK)
			INNER JOIN SingleSelection SS WITH (NOLOCK) 
				ON ss.SelectionID = S.SelectionID
			INNER JOIN MultipleSelection MS WITH (NOLOCK) 
				ON S.SelectionID = Ms.SelectionID
			INNER JOIN CandidateMaster cand WITH(NOLOCK)
				ON cand.CandidateID=S.CandidateID

			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON S.RequirementID = RM.RequirementID
			INNER JOIN RequirementLocation RL WITH(NOLOCK)
				ON RL.RequirementID=RM.RequirementID
			INNER JOIN DepartmentMaster DM WITH(NOLOCK)
				ON DM.DepartmentID=RM.DepartmentID
			INNER JOIN Beta_vw_AddressDetail RAD WITH(NOLOCK)

				ON RAD.AddressID=RL.AddressID
			INNER JOIN OfferAcceptedTXN oTxn WITH (NOLOCK) 
				ON oTxn.MultipleSelectionID= MS.MultipleSelectionID
			INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) 
				ON OAM.OfferAcceptedID= oTxn.OfferAcceptedID
			INNER JOIN ClientMaster CLM WITH (NOLOCK) 
				ON CLM.ClientID= RM.ClientID
			INNER JOIN OfferAcceptedChecklistDateTxn OCD WITH (NOLOCK) 
				ON OCD.OfferAcceptedID= OAM.OfferAcceptedID
			INNER JOIN OnboardingCheckListClientMappingTxn OCM WITH (NOLOCK) 				
				ON OCM.ClientID=CLM.ClientID
					AND OCM.DepartmentID=RM.DepartmentID 
					AND OCM.ZipCodeID=RAD.ZIPCodeID
					AND OCM.OnboardingCheckListMasterID=OCD.OnboardingCheckListMasterID
			INNER JOIN OnboardingCheckListMaster OBCM WITH(NOLOCK)
				ON OBCM.OnboardingCheckListMasterID=OCM.OnboardingCheckListMasterID
			WHERE S.CompanyID=@CompanyID
				AND ms.ActionTaken=7 
				AND ss.actionID=7
				AND ((@IsClient=0 AND 1 = 1) 
						OR (@IsClient = 1 AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientIDs, ','))))
				AND CAST(OCD.CreatedDate AS DATE) BETWEEN @StartDate AND @EndDate
				AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LoginUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LoginUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LoginUserID)
								))))

		ORDER BY OAM.offerAcceptedID DESC
		Offset @firstRecord rows
		Fetch Next @pageSize rows only OPTION (RECOMPILE);


		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

