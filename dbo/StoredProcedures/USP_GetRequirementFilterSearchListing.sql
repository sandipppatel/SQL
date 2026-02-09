CREATE PROCEDURE [USP_GetRequirementFilterSearchListing]
/*
			
			  Author:	Nehal and Haresh		
		Created date:	27th Aug 2015
		 Description:	Populating assign requirements  
		  Parameters:	Exec USP_GetRequirementFilterSearchListing 
						1,20,115,3,"08/01/2012","09/03/2015",0,0,12,0,1
						FYI - 115 - Sanofi client, 
							  12 - Hetal (Acct. mgr) 
							  and 3 - Closed requirement status.
							  Account Type 1 is for Rangam and Account Type 2 is Talon.
*/
(
	@PageNo INT,
	@PageSize INT= 20,          
	@ClientID	INT=0,
	@IsActive BIT = 1,
	@IsWiproRequirement BIT = 0,
	@RequirementFromDate DATETIME = NULL,
	@RequirementToDate DATETIME=NULL,
	@IsPriority BIT=0,
	@StatusID	INT=0, 
	@ActionID	INT=0, --Enable action when perticular action is done on View
	@DepartmentID	INT=0,
	--RC's
	@ResourceCoordinatorID	INT=0,
	--Recruiters
	@TeamLeadID INT=0,
	--AM's
	@AccountManagerID INT=0,
	--VMS Mgr
	@VMSManagerID INT=0,
	@AccountType INT=1


	----@PageNo INT,
	----@PageSize INT= 20,          
	----@ClientID	INT=0,
	 
	----@RequirementFromDate DATETIME = NULL,
	----@RequirementToDate DATETIME=NULL,
	----@StatusID	INT=0,	
	----@ResourceCoordinatorID	INT=0, --RC's	
	----@TeamLeadID INT=0, --Recruiters,Team Lead and Search Associates	
	----@AccountManagerID INT=0, --AM's	
	----@VMSManagerID INT=0, --VMS Mgr
	----@AccountType INT=1
	--@IsWiproRequirement BIT = 0, Future prospective (Parameter may be used in future)
	--@IsActive BIT = 1,
	--@IsPriority BIT=0,
	--@DepartmentID	INT=0,
	--@ActionID	INT=0, --Enable action when perticular action is done on View
)
AS
BEGIN TRY
	DECLARE @FirstRec int
		--DECLARE @LastRecord int
 
	--SET @FirstRecord = (@PageNo - 1) * @PageSize + 1 
	--SET @LastRecord = @FirstRecord + @PageSize - 1 
		SET @FirstRec = (@PageNo - 1) * @PageSize

 --;WITH CTE AS
 --(
 --SELECT  DENSE_RANK() OVER (ORDER BY rm.RequirementID) RowNum,
	--		 rm.RequirementID			
		SELECT RM.RequirementID,
				COUNT(RM.RequirementID) OVER() AS TotalCount
					
		 FROM	RequirementMaster RM WITH (NOLOCK)
					LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) 
						ON RM.RequirementID = RL.RequirementID
					LEFT OUTER JOIN AddressMaster AM WITH (NOLOCK) 
						ON RL.AddressID = AM.AddressID
					LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) 
						ON AM.ZIPCodeID = ZCM.ZIPCodeID
					LEFT OUTER JOIN CityMaster CM WITH (NOLOCK) 
						ON ZCM.CityID = CM.CityID
					LEFT OUTER JOIN StateMaster SM WITH (NOLOCK) 
						ON CM.StateID = SM.StateID
					LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) 
						ON RM.RequirementID = RR.RequirementID
					LEFT OUTER JOIN PayRateTypeMASter PRTM WITH (NOLOCK) 
						ON RR.PayRateTypeID = PRTM.PayRateTypeID
					LEFT OUTER JOIN JobTitleMaster JT WITH (NOLOCK) 
						ON RM.JobTitleID = JT.JobTitleID
					LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) 
						ON RM.ClientID = CLM.ClientID		
					LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
						ON RM.RequirementID = RST.RequirementID 
					LEFT OUTER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) 
						ON RM.RequirementID = RHMT.RequirementID
					LEFT OUTER JOIN ClientHiringManagerMASter CHMM WITH (NOLOCK) 
						ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
					LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) 
						ON RM.RequirementID = RUT.RequirementID
					LEFT OUTER JOIN RequirementPriorityStartDate RPSD WITH (NOLOCK) 
						ON RM.RequirementID = RPSD.RequirementID			    			
					LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) 
						ON RD.RequirementID = RM.RequirementID
		   WHERE	CLM.ClientAccountTypeID=@AccountType 
					AND CLM.ClientID = /*CASE WHEN @IsWiproRequirement = 1 
										 THEN 'Wipro'
										  ELSE*/  CASE  @ClientID 
													WHEN 0 THEN clm.ClientID
														ELSE @ClientID						
													END
									--END
			 AND CLM.IsActive = 1 
			 AND  RST.StatusID = (CASE @StatusID 
									WHEN 0 THEN rst.StatusID
										ELSE @StatusID						
									END)				   
			 AND (@VMSManagerID = 0 OR EXISTS ( SELECT 1 
												FROM ClientContactTxn CCT 
												WHERE RM.ClientID = CCT.ClientID 
												AND CCT.ClientContactTxnID = @VMSManagerID) 
				 )
			 AND ISNULL(RUT.TeamLead,0) = (CASE @TeamLeadID 
											WHEN 0 THEN ISNULL(rut.TeamLead,0)
												ELSE @TeamLeadID
											END)
			 AND ISNULL(rut.ResourceCoordinator,0) = (CASE @ResourceCoordinatorID 
														WHEN 0 THEN ISNULL(rut.ResourceCoordinator,0)
															ELSE	@ResourceCoordinatorID						
														END)
			 AND ISNULL(rut.AccountManager,0) = (CASE @AccountManagerID 
													WHEN 0 THEN  ISNULL(rut.AccountManager,0)
														ELSE	@AccountManagerID						
													END)			 
			 AND (RD.CreatedDate>=ISNULL(@RequirementFromDate,RD.CreatedDate) 
					OR RD.CreatedDate IS NULL)
			 AND (RD.CreatedDate<=ISNULL(@RequirementToDate,RD.CreatedDate) 
					OR RD.CreatedDate IS NULL)
			GROUP BY RM.RequirementID
			--Having count(*) > 1
			ORDER BY RM.RequirementID
						OFFSET @FirstRec ROWS FETCH FIRST @PageSize ROWS ONLY OPTION(RECOMPILE);	
 --)
 --SELECT  DISTINCT rm.RequirementID
	--		,(
	--		SELECT CONVERT(INT, MAX(CTE.RowNum))
	--		FROM CTE
	--		) AS TotalCount 
					
 --  FROM	RequirementMASter rm
	--		INNER JOIN CTE ON rm.RequirementID = CTE.RequirementID
	--		ORDER BY RM.RequirementID
	--			OFFSET @FirstRec ROWS FETCH FIRST @PageSize ROWS ONLY;		
 --   WHERE CTE.RowNum BETWEEN @FirstRecord AND @LAStRecord
	--ORDER BY rm.RequirementID 
		
END TRY       
BEGIN CATCH

    EXEC dbo.uspErrorHandling 

END CATCH

GO

