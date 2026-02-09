CREATE PROCEDURE [Beta_usp_RequirementAssign] 
/*
			
			  Author:	Nehal and Haresh		
		Created date:	28th Aug 2015
		 Description:	Procedure is useful for 
						Assigning Candidate or Requirement, viceversa
						from Candidate Matches and Requirement Matches, respectively.
		  Parameters:	FYI - 159 - AstraZeneca client
							  444 - USER ID or Login ID
						Exec usp_RequirementAssign 159
						Exec usp_RequirementAssign 159,NULL,NULL,1 -- For All Open
						Exec usp_RequirementAssign 159,NULL,1,NULL -- For All Assign
						Exec usp_RequirementAssign 0,316,0,0 -- For User Assign
						Exec usp_RequirementAssign 0,316,0,1 -- For User Assign
						Exec usp_RequirementAssign 159,316,NULL,NULL -- For My Assign ID.
						Exec usp_RequirementAssign 0,0,0,0,13842,1  
						Exec usp_RequirementAssign 105,313,0,0,0,1  
						Exec usp_RequirementAssign 105,316,0,01,0,0  
						Exec usp_RequirementAssign 3,0,0,01,0,0,0 
	Edit reference:		Task 1467
						Pipeline Filteration set by Sandip patel on 03/08/2016		
Update History :-
===================================================
SrNo.                        UpdatedDate                    UpdatedBy                     Description
1.							 22 Nov 2023					Kruti tur					  Added inner join for RequirementStatusTxn table to resolve pipeline prod bug
2.							 23 Apr 2024					kruti tur					  added StatusID in(1,6,13) for @AllAssign
3.							 10 Nov 2024					Haresh Kyada				  added compnayID filter for switch company in TA ATS
--================================================= 
declare*/
--DECLARE
 	@ClientID INT = 0,
	@MyAssignID INT = 0,
	@AllAssign BIT = 0,
	@AllOpen BIT = 0,
	@CandidateID INT = 0 ,
	@ClientAccountTypeID INT = 0,
	@PipelinedRequirement BIT =  0 ,
	@UserID int=  0,
	@CompanyID INT=1


AS
BEGIN
  BEGIN TRY
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
    SET NOCOUNT ON

    DECLARE @cmd           VARCHAR(MAX),
            @dropTempTable VARCHAR(1000)
 
        DECLARE @whereClause NVARCHAR(MAX)
        SET @whereClause = NULL
 
			DECLARE @Inhouse INT =0
			DECLARE @InHouseClientID INT=110
			
			SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
				inner join UserPermission UM WITH(NOLOCK)
					ON UM.PermissionID=P.PermissionID 
			 WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID
					
			IF @ClientID IS  NULL OR @ClientID = '' 
				BEGIN
					SET @ClientID=0
				END
				
			IF @MyAssignID IS NULL OR @MyAssignID = ''
				BEGIN
					SET @MyAssignID=0
				END
	IF (@ClientID=@InHouseClientID)
		BEGIN	
			SELECT RM.RequirementID
					,RM.RequirementCode
					,AD.CityName
					,AD.StateShortName AS StateName
					,AD.ZIPCode
					,BaseAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSe AD.BaseAddress END
					,jt.JobTitleText
				FROM  
					REQUIREMENTMASTER RM WITH (NOLOCK)
					LEFT OUTER JOIN RequirementUserTxn rul WITH (NOLOCK) ON  rul.RequirementID = rm.RequirementID
					LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON  rm.RequirementID = rl.RequirementID
					left join Beta_vw_AddressDetail AD WITH(NOLOCK)ON AD.AddressID=RL.AddressID
					LEFT OUTER JOIN JobTitleMASter jt WITH (NOLOCK) ON rm.JobTitleID = jt.JobTitleID 
					Left OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
				where RM.companyID=@CompanyID AND rul.IsTLApproved=1 and rul.IsRCApproved=1 
				AND NOT EXISTS (SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)  WHERE PipeLinedRequirementID = RM.RequirementID)
				AND ((@Inhouse>0 AND rm.ClientID=@InHouseClientID) 
					OR (@Inhouse=0 AND   rm.ClientID=@InHouseClientID 
					AND (exists(select 1 FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @UserID and a.IsRequirementAssignedActive=1)
					OR exists(select 1 FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @UserID)
					OR exists(select 1 FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @UserID)
					)))

				Order by RM.RequirementID desc 			
		END
	ELSE IF (@PipelinedRequirement = 0 OR @PipelinedRequirement is null)
		BEGIN					
			SELECT RM.RequirementID
					,RM.RequirementCode
					,AD.CityName
					,AD.StateShortName AS StateName
					,AD.ZIPCode
					,BaseAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSe AD.BaseAddress END
					,jt.JobTitleText
				FROM  
					REQUIREMENTMASTER RM WITH (NOLOCK)
					LEFT OUTER JOIN RequirementUserTxn rul WITH (NOLOCK) ON  rul.RequirementID = rm.RequirementID
					LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON  rm.RequirementID = rl.RequirementID
					left join Beta_vw_AddressDetail AD WITH(NOLOCK)ON AD.AddressID=RL.AddressID
					LEFT OUTER JOIN JobTitleMASter jt WITH (NOLOCK) ON rm.JobTitleID = jt.JobTitleID 
					Left OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
				where RM.companyID=@CompanyID AND rul.IsTLApproved=1 and rul.IsRCApproved=1 
				AND RM.ClientID<>@InHouseClientID				
				AND NOT EXISTS (SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)  WHERE PipeLinedRequirementID = RM.RequirementID)
				And ( ((@ClientID > 0 ) AND (RM.ClientID = @ClientID)	)OR(( @ClientID = 0 ) and 1 = 1))
				AND ((( @MyAssignID > 0) AND (exists(select 1 FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @MyAssignID) ))		
							OR((@MyAssignID = 0 ) and 1 = 1 ))
				AND (
						(
							((@AllAssign <> 0 and @AllAssign is not null and @AllAssign > 0) 
								AND 
							exists(select 1 FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID)
							and exists(select 1 FROM RequirementStatusTxn a Where a.RequirementID = RM.RequirementID and StatusID in(1,6,13))
							)	
						)		
							OR
						(
							(@AllAssign IS NULL OR @AllAssign = '' OR @AllAssign = 0 ) 
								and 1 = 1 
						)
					)
				AND (
						(
							(@AllOpen <> 0 and @AllOpen is not null AND @AllOpen > 0)
								AND 
							exists(select 1 FROM RequirementStatusTxn a Where a.RequirementID = RM.RequirementID and StatusID = 1)
						)		
							OR
						(
							(@AllOpen IS NULL OR @AllOpen = '' OR @AllOpen = 0 ) 
								and 1 = 1 
						)
					)
				AND (
						(
							(@ClientAccountTypeID <> '' and @ClientAccountTypeID is not null AND @ClientAccountTypeID > 0)
								AND 
								CLM.ClientAccountTypeID =  @ClientAccountTypeID
						)		
							OR
						(
							(@ClientAccountTypeID IS NULL OR @ClientAccountTypeID = '' OR @ClientAccountTypeID = 0 ) 
								and 1 = 1 
						)
					)
				AND (
						(
							(@CandidateID <> '' and @CandidateID is not null AND @CandidateID > 0)
								AND 
							 Exists ( Select 1 from Selection S WITH(NOLOCK) Where S.RequirementID = RM.RequirementID and S.CandidateID =  @CandidateID)
						)		
							OR
						(
							(@CandidateID IS NULL OR @CandidateID = '' OR @CandidateID = 0 ) 
								and 1 = 1 
						)
					)	
					Order by RM.RequirementID desc 		
		END
	ELSE IF (@PipelinedRequirement = 1)
		BEGIN
			SELECT RM.RequirementID
				,RM.RequirementCode
				,ad.CityName
				,ad.StateShortName AS StateName
				,ad.ZIPCode
				,BaseAddress=CASE WHEN RM.IsRemoteLocation=1 THEN 'Remote' ELSe ad.BaseAddress END
				,jt.JobTitleText
			FROM  
				REQUIREMENTMASTER RM WITH (NOLOCK)
				LEFT OUTER JOIN RequirementUserTxn rul WITH (NOLOCK) ON  rul.RequirementID = rm.RequirementID
				LEFT OUTER JOIN RequirementLocation rl WITH (NOLOCK) ON  rm.RequirementID = rl.RequirementID
				LEFT OUTER JOIN Beta_vw_AddressDetail ad WITH (NOLOCK)  ON rl.AddressID = ad.AddressID
				LEFT OUTER JOIN JobTitleMASter jt WITH (NOLOCK) ON rm.JobTitleID = jt.JobTitleID 
				Left OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
				INNER JOIN RequirementStatusTxn RStxn WITH(NOLOCK) ON RStxn.RequirementID = rm.RequirementID
				LEFT JOIN (SELECT  ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC)RN,  
										PipeLinedRequirementID, IsActive
									FROM RequirementPipelineTxn WITH (NOLOCK) )X ON X.RN = 1  AND X.PipeLinedRequirementID  = RM.RequirementID AND X.IsActive = 1
			WHERE RM.companyID=@CompanyID AND rul.IsTLApproved=1 and rul.IsRCApproved=1 AND RStxn.StatusID = 10
			AND RM.ClientID<>@InHouseClientID	
			And ( 
					(
						(@ClientID IS NOT NULL AND @ClientID <> '' and @ClientID > 0 ) 
							AND 
						(RM.ClientID = @ClientID)	
					)
						OR
					(
						(@ClientID IS NULL OR @ClientID = '' OR @ClientID = 0 ) 
							and 1 = 1 
					)
				)
			AND (
					(
						(@MyAssignID IS NOT NULL AND @MyAssignID <> '' AND @MyAssignID > 0) 
							AND 
						(exists(select 1 FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @MyAssignID) )	
					)		
						OR
					(
						(@MyAssignID IS NULL OR @MyAssignID = '' OR @MyAssignID = 0 ) 
							and 1 = 1 
					)
				)
			AND (
					(
						(@ClientAccountTypeID <> '' and @ClientAccountTypeID is not null AND @ClientAccountTypeID > 0)
							AND 
							CLM.ClientAccountTypeID =  @ClientAccountTypeID
					)		
						OR
					(
						(@ClientAccountTypeID IS NULL OR @ClientAccountTypeID = '' OR @ClientAccountTypeID = 0 ) 
							and 1 = 1 
					)
				)
			AND (
					(
						(@CandidateID <> '' and @CandidateID is not null AND @CandidateID > 0)
							AND 
							Exists ( Select 1 from Selection S WITH(NOLOCK) Where S.RequirementID = RM.RequirementID and S.CandidateID =  @CandidateID)
					)		
						OR
					(
						(@CandidateID IS NULL OR @CandidateID = '' OR @CandidateID = 0 ) 
							and 1 = 1 
					)
				)	
		
				Order by RM.RequirementID desc 
		END

    SET NOCOUNT OFF

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

