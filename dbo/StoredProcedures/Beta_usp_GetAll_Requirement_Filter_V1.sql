CREATE PROCEDURE  [Beta_usp_GetAll_Requirement_Filter_V1]
--=============================================
--Author		: SANDIP PATEL
--Create date	: 04-11-2015
--Description	: Search Requirements
--Parameters	: Default parameters are Only Open Requirement means  status = 1 and Order by Job Title with Asc Order.
-- Modifed By : Sweta Rana 
--Modified  Date : 15-10-2019
-- Search By SDMID 

--Updated ON  - 23/7/2020 - Sweta Rana
--LEFT JOIN JobtypeMaster -- Bill rate payrate replaced by salary when jobtype is permanent

--Modified By Sweta Rana -- 21-12-2020
-- Search By Rangam Category(earlier names as Category) And Client Category

--Modifies By Sweta Rana -- 22-12-2020
--Search Director Service Delivery

--Modified By Sweta Rana - 29-12-2020
-- Search By ZipCodeID

------    SP CREATED WITH V1 DUE TO IMPROVE THE SP PERFORMANCE.
/*

EXEC [dbo].[Beta_usp_GetAll_Requirement_Filter_V1]
@PageNo                   = 1,
@PageSize                 = 20,
@IsAllRequirement         = 1,
@SearchString             = '"Associate Account Manager"',
@ClientID                 = NULL,
@VMSManagerID             = NULL,
@StatusID                 = 1,
@StartDate                = NULL,
@EndDate                  = NULL,
@StateID                  = NULL,
@UserID                   = 1516,
@AccountTypeID            = 1,
@RoleID                   = 8,
@AccountManagerID         = NULL,
@TeamLeadID               = NULL,
@RecruiterID              = NULL,
@OnlyPipelineRequirement  = 0,
@PipelineStatusID         = NULL,
@IsRAR                    = 0,
@IsVetsRequirement        = 0,
@IsJobPostOnZipRecruiter  = 0,
@OrderBy                  = 'RequirementID',
@SortBy                   = 'DESC',
@CompanyID                = 1,
@SDMID					  = null,
@ClientIDs				  = NULL
,@FromAdminHeader		  = 0,
@IsJobRemote			  = 0,
@RangamCategoryIDs		  = NULL, 
@ClientCategory			  = NULL, 
@DSDID					  = null,
@ZipCodeID				  = NULL  
,@Miles					  = NULL
,@CountryID				  = null
 
DECLARE 
*/

@PageNo                  INT           = 1,
@PageSize                INT           = 20,
@IsAllRequirement        BIT           = NULL,
@SearchString            VARCHAR(1500) = '""',
@ClientID                INT           = NULL,
@VMSManagerID            INT           = NULL,
@StatusID                INT           = 1,
@StartDate               DATETIME      = NULL,
@EndDate                 DATETIME      = NULL,
@StateID                 INT           = NULL,
@UserID                  INT           = 0,
@AccountTypeID           INT           = NULL,
@RoleID                  INT           = 0,
@AccountManagerID        INT           = NULL,
@TeamLeadID              INT           = NULL,
@RecruiterID             INT           = NULL,
@OnlyPipelineRequirement BIT           = 0,
@PipelineStatusID        BIT           = NULL,
@IsRAR                   BIT           = 0,
@IsVetsRequirement       BIT           = 0,
@IsJobPostOnZipRecruiter BIT		    = 0,
@OrderBy                 VARCHAR(50)   = 'RequirementID',
@SortBy                  VARCHAR(5)    = 'DESC',
@CompanyID               TINYINT       = 1,
@SDMID					INT			=1,
@ClientIDs				VARCHAR(2000)=NULL
,@FromAdminHeader		BIT			= 0,
@IsJobRemote			BIT		    = 0,
@RangamCategoryIDs		VARCHAR(2000)=NULL, 
@ClientCategory			VARCHAR(2000)=NULL, 
@DSDID					INT			= 0,
@ZipCodeID				INT			= 0, 
@Miles					INT			= 0,		
@CountryID				INT			= 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             DECLARE @FirstRec INT, @SCNT INT= 1; --, @IsVetsRequirementUser bit = 0    
             SELECT @FirstRec = (@PageNo - 1) * @PageSize;
		   
             IF OBJECT_ID('tempdb..#BasicSearchRequirement')IS NOT NULL
			 BEGIN
				DROP TABLE #BasicSearchRequirement;	   
			 END
             IF OBJECT_ID('tempdb..#BasicSearchRequirementID')IS NOT NULL
			 BEGIN
				DROP TABLE #BasicSearchRequirementID;
			 END
             IF OBJECT_ID('tempdb..#TempRequirementIDs')IS NOT NULL
			 BEGIN
				DROP TABLE #TempRequirementIDs;
			 END

             CREATE TABLE #BasicSearchRequirement(RequirementID INT);
             CREATE TABLE #BasicSearchRequirementID(RequirementID INT);
             CREATE TABLE #TempRequirementIDs(RequirementID INT, ID INT Identity(1,1), Cnt int);
	
			 DECLARE @Inhouse INT =0
			 DECLARE @InHouseClientID INT=110
			 SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
				INNER JOIN UserPermission UM WITH(NOLOCK)
					ON UM.PermissionID=P.PermissionID 
			 WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@UserID
             
			 
           
		   
		     IF @StartDate IS NULL
                OR @StartDate = ''
                 BEGIN
                     SET @StartDate = DATEADD(year, -10, GETDATE()); ------   Sandip Patel -- Edited last 3 month  - on 3 nov 2022
                 END;

             IF @EndDate IS NULL
                OR @EndDate = ''
                 BEGIN
                     SET @EndDate = GETDATE();
                 END;
			
			SET @EndDate=DATEADD(ms, 86399997,@EndDate);

			-----------  User Role Wise Requirement List --------------------
			IF OBJECT_ID('tempdb..#UserRoleWiseRequirementIDs')IS NOT NULL
			 BEGIN
				DROP TABLE #UserRoleWiseRequirementIDs;
			 END
             CREATE TABLE #UserRoleWiseRequirementIDs(RequirementID INT);

			IF @RoleID IN(10, 14, 8)
			BEGIN
				INSERT INTO #UserRoleWiseRequirementIDs(RequirementID)
					select RequirementID FROM RequirementAssignTxn a  WITH (NOLOCK) Where a.UserID = @UserID AND a.IsRequirementAssignedActive=1
						UNION 
					select RequirementID FROM RequirementUserTxn a  WITH (NOLOCK) Where  @UserID in (a.AccountManager,  a.TeamLead)

			END
			ELSE
			BEGIN
				INSERT INTO #UserRoleWiseRequirementIDs(RequirementID)
				select RequirementID FROM RequirementAssignTxn a  WITH (NOLOCK) Where a.UserID = @UserID AND a.IsRequirementAssignedActive=1
					UNION 
				select RequirementID FROM RequirementUserTxn a  WITH (NOLOCK) Where  @UserID in (a.AccountManager,  a.TeamLead, a.SDMID)

			END


																										 

			---------------  Default filter - StatusId, UserRolewise requiremts, Date range ----------------------
			INSERT INTO #BasicSearchRequirementID
			SELECT RM.RequirementID
                FROM RequirementMaster RM WITH (NOLOCK)
					INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
					INNER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
				WHERE RM.CompanyID = @CompanyID
                                  AND (((@StatusID is null OR @StatusID = 0 ) and 1=1) OR (@StatusID > 0 and RST.StatusID = @StatusID))
								  AND  ISNULL(RD.ModifiedDate, ISNULL(rm.ModifiedDate, rm.CreatedDate)) 
									BETWEEN  @StartDate AND   @EndDate 
								  AND ((@FromAdminHeader = 1 and ((@Inhouse>0 AND 1=1) OR (@Inhouse=0 AND RM.ClientID <> @InHouseClientID))) 
										OR (@FromAdminHeader <> 1 and  1=1)
										)



			 

			 IF @OnlyPipelineRequirement > 0
                 BEGIN
                     -- PRINT '@OnlyPipelineRequirement';
                     IF @IsAllRequirement = 0 --if @all is 0 then search in only user assign else search in all requirement
                         BEGIN
                             INSERT INTO #BasicSearchRequirementID(RequirementID)
                                    SELECT RM.RequirementID
                                    FROM RequirementMaster RM WITH (NOLOCK)
                                         INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                         INNER JOIN
											(
												SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
													   PipeLinedRequirementID,
													   IsActive
												FROM RequirementPipelineTxn WITH (NOLOCK)
											) X ON X.RN = 1
                                           AND X.PipeLinedRequirementID = RM.RequirementID
                                    WHERE  CM.ClientAccountTypeID = @AccountTypeID
                                          AND (((@PipelineStatusID IS NOT NULL
                                                 AND @PipelineStatusID = 1)
                                                AND X.IsActive = 1)
                                               OR ((@PipelineStatusID IS NOT NULL
                                                    AND @PipelineStatusID = 0)
                                                   AND X.IsActive = 0)
                                               OR ((@PipelineStatusID IS NULL)
                                                   AND 1 = 1))
											AND 
												((@Inhouse > 0 AND 1=1)
														OR( @Inhouse=0 AND 
													((RM.ClientID <> @InHouseClientID)
														OR 
														EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT WHERE URWT.RequirementID = RM.RequirementID)
													)))
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB1   WHERE BB1.RequirementID = RM.RequirementID)
											;
                         END;
                     ELSE
                         BEGIN
                             IF(@RoleID IN(10, 14, 8))  --Search Associate,Team Lead,Recruiter
                                 BEGIN
                                     INSERT INTO #BasicSearchRequirementID
                                            SELECT 
                                                   RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                                 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                                 INNER JOIN
                                            (
                                                SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
                                                       PipeLinedRequirementID,
                                                       IsActive
                                                FROM RequirementPipelineTxn WITH (NOLOCK)
                                            ) X ON X.RN = 1
                                                   AND X.PipeLinedRequirementID = RM.RequirementID
                                            WHERE RM.CompanyID = @CompanyID
												  --AND ((@Inhouse>0 AND 1=1) OR (@Inhouse=0 AND RM.ClientID<>@InHouseClientID))
                                                  AND CM.ClientAccountTypeID = @AccountTypeID
                                                  AND (((@PipelineStatusID IS NOT NULL
                                                         AND @PipelineStatusID = 1)
                                                        AND X.IsActive = 1)
														OR ((@PipelineStatusID IS NOT NULL
                                                            AND @PipelineStatusID = 0)
                                                           AND X.IsActive = 0)
															OR ((@PipelineStatusID IS NULL)
                                                           AND 1 = 1))
													AND ((@Inhouse>0 AND 1=1)
															OR( @Inhouse=0 AND 
														(RM.ClientID<>@InHouseClientID
														OR  
															EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT   WHERE URWT.RequirementID = RM.RequirementID)
														)))
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB11   WHERE BB11.RequirementID = RM.RequirementID)

											union 
												SELECT 
													   RM.RequirementID
												FROM RequirementMaster RM WITH (NOLOCK)
													 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
																										  AND RUT.IsRequirementAssignedActive = 1
													 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
													 INNER JOIN
												(
													SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
														   PipeLinedRequirementID,
														   IsActive
													FROM RequirementPipelineTxn WITH (NOLOCK)
												) X ON X.RN = 1
													   AND X.PipeLinedRequirementID = RM.RequirementID
											WHERE RM.CompanyID = @CompanyID
												AND RUT.UserID = @UserID 
												AND RM.ClientID=@InHouseClientID
												AND CM.ClientAccountTypeID = @AccountTypeID
												AND (((@PipelineStatusID IS NOT NULL
                                                AND @PipelineStatusID = 1)
												AND X.IsActive = 1)
												OR ((@PipelineStatusID IS NOT NULL
                                                    AND @PipelineStatusID = 0)
                                                   AND X.IsActive = 0)
												OR ((@PipelineStatusID IS NULL)
                                                   AND 1 = 1))
												 	AND ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
											(RM.ClientID<>@InHouseClientID
											OR 
												EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT  WHERE URWT.RequirementID = RM.RequirementID)
												)))
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB12  WHERE BB12.RequirementID = RM.RequirementID)
                                 END;
                             ELSE
                                 BEGIN
                                     INSERT INTO #BasicSearchRequirementID
                                            SELECT  
                                                   RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                                 INNER JOIN
                                            (
                                                SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
                                                       PipeLinedRequirementID,
                                                       IsActive,
                                                       CreatedDate
                                                FROM RequirementPipelineTxn WITH (NOLOCK)
                                            ) X ON X.RN = 1
                                                   AND X.PipeLinedRequirementID = RM.RequirementID
                                            WHERE RM.CompanyID = @CompanyID
													AND ((@Inhouse>0 AND 1=1) OR (@Inhouse=0 AND RM.ClientID<>@InHouseClientID))
                                                  AND (((@PipelineStatusID IS NOT NULL
                                                         AND @PipelineStatusID = 1)
                                                        AND X.IsActive = 1)
                                                       OR ((@PipelineStatusID IS NOT NULL
                                                            AND @PipelineStatusID = 0)
                                                           AND X.IsActive = 0)
                                                       OR ((@PipelineStatusID IS NULL)
                                                           AND 1 = 1))
														AND ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
											(RM.ClientID<>@InHouseClientID
											OR 
											EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT  WHERE URWT.RequirementID = RM.RequirementID)
											)))
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB1   WHERE BB1.RequirementID = RM.RequirementID)

											UNION 
												SELECT  
													   RM.RequirementID
												FROM RequirementMaster RM WITH (NOLOCK)
													 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
																										  AND RUT.IsRequirementAssignedActive = 1
													 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
													 INNER JOIN
												(
													SELECT ROW_NUMBER() OVER(PARTITION BY PipeLinedRequirementID ORDER BY RequirementPipelineTxnID DESC) RN,
														   PipeLinedRequirementID,
														   IsActive
													FROM RequirementPipelineTxn WITH (NOLOCK)
												) X ON X.RN = 1
													   AND X.PipeLinedRequirementID = RM.RequirementID
											WHERE RM.CompanyID = @CompanyID
												AND RUT.UserID = @UserID 
												AND RM.ClientID=@InHouseClientID
												AND CM.ClientAccountTypeID = @AccountTypeID
												AND (((@PipelineStatusID IS NOT NULL
                                                AND @PipelineStatusID = 1)
												AND X.IsActive = 1)
												OR ((@PipelineStatusID IS NOT NULL
                                                    AND @PipelineStatusID = 0)
                                                   AND X.IsActive = 0)
												OR ((@PipelineStatusID IS NULL)
                                                   AND 1 = 1))
											AND ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
											(RM.ClientID<>@InHouseClientID
											OR 
											EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT WHERE URWT.RequirementID = RM.RequirementID)
											 )))
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB1  WHERE BB1.RequirementID = RM.RequirementID);
                                 END;
                         END;
                 END;
				 ELSE
				 BEGIN
					   IF @IsAllRequirement = 0 --if @all is 0 then search in only user assign else search in all requirement
                         BEGIN
                             INSERT INTO #BasicSearchRequirementID(RequirementID)
                                    SELECT 
                                           RM.RequirementID
                                    FROM RequirementMaster RM WITH (NOLOCK)
                                         INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                                                                              AND RUT.IsRequirementAssignedActive = 1
                                         INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                    WHERE RM.CompanyID = @CompanyID
                                          AND RUT.UserID = @UserID
                                          AND CM.ClientAccountTypeID = @AccountTypeID
                                          AND NOT EXISTS
											(
												SELECT 1
												FROM RequirementPipelinetxn WITH (NOLOCK)
												WHERE PipeLinedRequirementID = RM.RequirementID
											)
										AND ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
											(RM.ClientID<>@InHouseClientID
											OR 
											EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT   WHERE URWT.RequirementID = RM.RequirementID)
											)))
										AND EXISTS (Select 1 from #BasicSearchRequirementID BB1  WHERE BB1.RequirementID = RM.RequirementID);
                         END;
                     ELSE
                         BEGIN
                             IF(@RoleID IN(10, 14, 8))--Search Associate,Team Lead,Recruiter
                                 BEGIN
                                     --PRINT 'role IN(10, 14, 8)';
                                     INSERT INTO #BasicSearchRequirementID(RequirementID)
                                            SELECT RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                                 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
                                            WHERE RM.CompanyID = @CompanyID
												  AND CM.ClientAccountTypeID = @AccountTypeID
                                                  AND NOT EXISTS
													(
														SELECT 1
														FROM RequirementPipelinetxn WITH (NOLOCK)
														WHERE PipeLinedRequirementID = RM.RequirementID
													)
											AND ((@Inhouse>0 AND 1=1)
											OR( @Inhouse=0 AND 
											(RM.ClientID<>@InHouseClientID
											OR 
											EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT  WHERE URWT.RequirementID = RM.RequirementID)
											)))  
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB1   WHERE BB1.RequirementID = RM.RequirementID)
 	

											UNION  
											 SELECT  
												RM.RequirementID
											FROM RequirementMaster RM WITH (NOLOCK)
												 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) 
													ON RUT.RequirementID = RM.RequirementID AND RUT.IsRequirementAssignedActive = 1
												 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
											WHERE RM.CompanyID = @CompanyID
												AND RUT.UserID = @UserID AND RM.ClientID=@InHouseClientID
												AND CM.ClientAccountTypeID = @AccountTypeID
												AND ((@Inhouse>0 AND 1=1)
													OR( @Inhouse=0 AND 
													(RM.ClientID<>@InHouseClientID
														OR (EXISTS(select 1 FROM RequirementUserTxn a WITH (NOLOCK) 
														Where a.RequirementID = RM.RequirementID and  @UserID  in (a.AccountManager, a.TeamLead )))	  -------- SANDIP PATEL Add - marge two query into one.	Added on 03Nov2022
													)))
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB1 WHERE BB1.RequirementID = RM.RequirementID);
                                 END;
                             ELSE
                                 BEGIN
                                     --PRINT 'role admin';
                                     INSERT INTO #BasicSearchRequirementID(RequirementID)
                                            SELECT RM.RequirementID
                                            FROM RequirementMaster RM WITH (NOLOCK)
                                            WHERE RM.CompanyID = @CompanyID
											AND NOT EXISTS
                                            (
                                                SELECT 1
                                                FROM RequirementPipelinetxn WITH (NOLOCK)
                                                WHERE PipeLinedRequirementID = RM.RequirementID
                                            )
											AND ((@Inhouse>0 AND 1=1)
													OR( @Inhouse=0 AND 
													(RM.ClientID<>@InHouseClientID
													OR 
														EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT   WHERE URWT.RequirementID = RM.RequirementID)
														)))
											AND EXISTS (Select 1 from #BasicSearchRequirementID BB1  WHERE BB1.RequirementID = RM.RequirementID)
												

										UNION  
											SELECT RM.RequirementID
											FROM RequirementMaster RM WITH (NOLOCK)
												 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) 
													ON RUT.RequirementID = RM.RequirementID AND RUT.IsRequirementAssignedActive = 1
												 INNER JOIN ClientMaster CM WITH (NOLOCK) ON CM.ClientID = RM.ClientID
											WHERE RM.CompanyID = @CompanyID
												  AND RUT.UserID = @UserID
												  AND CM.ClientAccountTypeID = @AccountTypeID
												  AND ((@Inhouse>0 AND 1=1)
													OR( @Inhouse=0 AND 
													(RM.ClientID<>@InHouseClientID
													OR 
														EXISTS (Select 1 from #UserRoleWiseRequirementIDs URWT   WHERE URWT.RequirementID = RM.RequirementID)
													)))
												  AND EXISTS (Select 1 from #BasicSearchRequirementID BB1   WHERE BB1.RequirementID = RM.RequirementID);
                                 END;
                         END;
				 END;
				 			   

			     INSERT INTO #BasicSearchRequirement(RequirementID)
                    SELECT RequirementID FROM #BasicSearchRequirementID;


			--Select * from #BasicSearchRequirement with(nolock)

			IF OBJECT_ID('tempdb..#UserRoleWiseRequirementIDs')IS NOT NULL
			 BEGIN
				DROP TABLE #UserRoleWiseRequirementIDs;
			 END
				--==============Insert into Search Query log Table.==================================================
			DECLARE  @Req_SearchQueryLogId TABLE (Req_SearchQueryLogId INT)

			INSERT INTO @Req_SearchQueryLogId(Req_SearchQueryLogId)	
			EXEC [dbo].[usp_IU_SearchQueryLog] 
				@SearchQueryLogId  = 0,
				@StoredProcName  = 'Beta_usp_GetAll_Requirement_Filter',
				@SearchString = @SearchString,
				@UserID = @UserID
			
             ------------Basic Search 
             IF(@SearchString IS NOT NULL
                AND @SearchString <> '' AND @SearchString <> '""')
                 BEGIN
                     --PRINT 'Search string';
				
                     --Select  @SearchString = dbo.udf_ProperStringforFullTextSearch(@SearchString) ---replace(replace(@SearchString,char(147),char(34)),char(148),char(34))

                     INSERT INTO #BasicSearchRequirement WITH(TABLOCKX)
                            SELECT RM.RequirementID
                            FROM RequirementSearchString RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(SearchString, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS((RequirementCode,
                                                RequirementJobDescription,
                                                ClientJobCode,
                                                ActualRequirement), @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(ZipCode, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 INNER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(CityName, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(JobTitleText, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            )
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMASter RM WITH (NOLOCK)
                                 INNER JOIN ClientMaster CMst ON RM.ClientID = CMst.ClientID
                            WHERE RM.CompanyID = @CompanyID
                                  AND CONTAINS(ClientName, @SearchString)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;

             -------State Wise Search----------------
             IF @StateID <> 0
                 BEGIN
                   --  PRINT 'stateid';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                                 LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                            WHERE RM.CompanyID = @CompanyID
                                  AND SM.StateID = @StateID
                                  AND EXISTS
									(
										SELECT 1
										FROM #BasicSearchRequirementID
										WHERE RequirementID = rm.RequirementID
									)
                            UNION
                            SELECT RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 LEFT OUTER JOIN RequirementOtherLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                                 LEFT OUTER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                                 LEFT OUTER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID
                                 LEFT OUTER JOIN CityMASter CM WITH (NOLOCK) ON ZCM.CityID = CM.CityID
                                 LEFT OUTER JOIN StateMASter SM WITH (NOLOCK) ON CM.StateID = SM.StateID
                            WHERE RM.CompanyID = @CompanyID
                                  AND SM.StateID = @StateID
                                  AND EXISTS
									(
										SELECT 1
										FROM #BasicSearchRequirementID
										WHERE RequirementID = rm.RequirementID
									);
                     SET @SCNT = @SCNT + 1;
                 END;


             ------ Client Wise Search -----------
             IF @ClientIDs IS NOT NULL
                AND @ClientIDs <> ''
                 BEGIN
				
                   --  PRINT 'clientID';
                     INSERT INTO #BasicSearchRequirement(RequirementID)
                            SELECT RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
							INNER JOIN DBO.Split(@ClientIDs, ',')clients
							  ON clients.data=rm.ClientID
                            WHERE RM.CompanyID = @CompanyID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;

			-----Rangam Category Wise Searc-------------- //Added By sweta Rana - 21-12-2020
			IF @RangamCategoryIDs IS NOT NULL
                AND @RangamCategoryIDs <> ''
                 BEGIN
				
                   --  PRINT 'clientID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
							INNER JOIN DBO.Split(@RangamCategoryIDs, ',')rangamcategory
							  ON rangamcategory.data=rm.CategoryID
                            WHERE RM.CompanyID = @CompanyID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;


			--------Client Category Wise Search------------ //Added By sweta Rana - 21-12-2020
			IF @ClientCategory IS NOT NULL
                AND @ClientCategory <> ''
                 BEGIN
					DECLARE @Searchclientcategory varchar(2000)
						SET  @Searchstring= (SELECT dbo.udf_ProperStringforFullTextSearch(@ClientCategory))
				
                   --  PRINT 'clientID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RCD.RequirementID
                            FROM RequirementCategoryDetail RCD WITH (NOLOCK)
								INNER JOIN RequirementMaster RM WITH(NOLOCK)
								ON RCD.RequirementID=RM.RequirementID
                            WHERE  EXISTS(Select 1 from DBO.Split(@ClientCategory, ',') Where PATINDEX('%'+ data+'%',RequirementClientCategory) >= 1)
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;


			--------ZipCode Wise Search
			IF @ZipCodeID <> 0
                 BEGIN

				 IF @Miles=0 OR @Miles is NULL
					BEGIN
						SET @Miles=5
					END

				 DECLARE @OLat FLOAT,@OLong FLOAT
				 DECLARE @GEO1 GEOGRAPHY=NULL
					
					SELECT @OLat=zm.Latitude
						,@OLong=zm.Longitude 
					FROM ZIPCodeMaster ZM WITH (NOLOCK) 
					WHERE zm.ZIPCodeID=@ZipCodeID
					

					--==================================================
					IF @OLat IS NOT NULL AND @OLong IS NOT NULL
						BEGIN
						
						SET @geo1= GEOGRAPHY::Point(@OLat, @OLong, 4326)					
				
						;with TmpMiles as (	
							
									SELECT RL.RequirementID,
										   ISNULL(ZCM.Latitude,0) Latitude,
										   ISNULL(ZCM.Longitude,0) Longitude
											FROM RequirementLocation RL WITH (NOLOCK) 
												INNER JOIN AddressMaster AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
												INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                
											WHERE RL.CompanyID = 1
											AND EXISTS ( SELECT 1 FROM #BasicSearchRequirementID ss WHERE ss.RequirementID = RL.RequirementID )
						 
										UNION
									SELECT RL.RequirementID,
											ISNULL(ZCM.Latitude,0) Latitude,
											ISNULL(ZCM.Longitude,0) Longitude
											FROM  RequirementOtherLocation RL WITH (NOLOCK) 
													INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID                            
													INNER JOIN ZIPCodeMaster ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID                                
											WHERE RL.CompanyID = 1
											AND EXISTS ( SELECT 1 FROM #BasicSearchRequirementID bb WHERE bb.RequirementID = RL.RequirementID )
								                                  
						) , TM as (
							SELECT RequirementID,
								CASE WHEN Longitude IS NOT NULL THEN ROUND((@geo1.STDistance(GEOGRAPHY::Point(Latitude,Longitude, 4326)))/ 1609.344, 2) ELSE 0 END  as Miles						
									FROM TmpMiles
								)
								INSERT INTO #BasicSearchRequirement(RequirementID)
								Select RequirementID
									from TM
									Where Miles <= 100 
							
							SET @SCNT = @SCNT + 1;
					END
                 END;

			--------- 'AccountManagerID' -----------------------
             IF @AccountManagerID IS NOT NULL
                AND @AccountManagerID <> 0
                 BEGIN
                --     PRINT 'AccountManagerID';
                     INSERT INTO #BasicSearchRequirement(RequirementID)
                            SELECT DISTINCT RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.AccountManager = @AccountManagerID
                                  AND EXISTS
										(
											SELECT 1
											FROM #BasicSearchRequirementID
											WHERE RequirementID = rm.RequirementID
										);
                     SET @SCNT = @SCNT + 1;
                 END;

             ------ VMS Manager of Requirement Search -----------
             IF @VMSManagerID IS NOT NULL
                AND @VMSManagerID <> 0
                 BEGIN
                  --   PRINT 'VMSManagerID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementVMSManager RM WITH (NOLOCK)
                                 INNER JOIN ClientContactTxn RUT WITH (NOLOCK) ON RUT.ClientContactTxnID = RM.ClientContactTxnID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.ClientContactTxnID = @VMSManagerID
                                  AND EXISTS
									(
										SELECT 1
										FROM #BasicSearchRequirementID
										WHERE RequirementID = rm.RequirementID
									)
							UNION 
							SELECT DISTINCT RequirementID 
								FROM RequirementAssignTxn a Where a.UserID= @TeamLeadID 
								AND a.CompanyID = @CompanyID
								AND EXISTS
									(
										SELECT 1
										FROM #BasicSearchRequirementID
										WHERE RequirementID = a.RequirementID
									)	


                     SET @SCNT = @SCNT + 1;
                 END;


             ------ Team Lead of Requirement Search -----------
             IF @TeamLeadID IS NOT NULL
                AND @TeamLeadID <> 0
                 BEGIN
                   --  PRINT 'TeamLeadID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.TeamLead = @TeamLeadID
                                  AND EXISTS
									(
										SELECT 1
										FROM #BasicSearchRequirementID
										WHERE RequirementID = rm.RequirementID
									)
							UNION 
							 SELECT  DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.UserID = @TeamLeadID
                                  AND rut.IsRequirementAssignedActive = 1
                                  AND EXISTS
									(
										SELECT 1
										FROM #BasicSearchRequirementID
										WHERE RequirementID = rm.RequirementID
									);
                     SET @SCNT = @SCNT + 1;
                 END;


             ------ Recruiter of Requirement Search -----------
             IF @RecruiterID IS NOT NULL
                AND @RecruiterID <> 0
                 BEGIN
                   --  PRINT 'RecruiterID';
                     INSERT INTO #BasicSearchRequirement				
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.UserID = @RecruiterID
                                  AND rut.IsRequirementAssignedActive = 1
                                  AND EXISTS
										(
											SELECT 1
											FROM #BasicSearchRequirementID
											WHERE RequirementID = rm.RequirementID
										);
                     SET @SCNT = @SCNT + 1;
                 END;

			 ------ Service Delivery Manager of Requirement Search  
             IF @SDMID IS NOT NULL
                AND @SDMID <> 0
                 BEGIN
                   --  PRINT 'Service Delivery Manager ID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.SDMID = @SDMID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;

			------Director Serice Delivery 
			IF @DSDID IS NOT NULL
                AND @DSDID <> 0
                 BEGIN
                   --  PRINT 'Service Delivery Manager ID';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                                 INNER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                            WHERE RM.CompanyID = @CompanyID
                                  AND RUT.DSDID = @DSDID
                                  AND EXISTS
                            (
                                SELECT 1
                                FROM #BasicSearchRequirementID
                                WHERE RequirementID = rm.RequirementID
                            );
                     SET @SCNT = @SCNT + 1;
                 END;

			------ Vetran requirement ---------------
            IF @IsVetsRequirement = 1
                 BEGIN
                   --  PRINT 'IsVetsRequirement';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND RM.IsVetsRequirement = @IsVetsRequirement;
                     SET @SCNT = @SCNT + 1;
                 END;

			---------  Zip Recruiter Requirement --------------------
			IF @IsJobPostOnZipRecruiter > 0 
				BEGIN
				--  PRINT '@IsJobPostOnZipRecruiter';
                     INSERT INTO #BasicSearchRequirement
                            SELECT DISTINCT
                                   RM.RequirementID
                            FROM RequirementMaster RM WITH (NOLOCK)
                            WHERE RM.CompanyID = @CompanyID
                                  AND RM.IsJobPostInZipRecruiter = @IsJobPostOnZipRecruiter;
                     SET @SCNT = @SCNT + 1;
				END


			----------  Remot Jobs filter ---------------------
			IF @IsJobRemote > 0 
			BEGIN
			--  PRINT '@IsJobRemote';
                    INSERT INTO #BasicSearchRequirement
                        SELECT DISTINCT
                                RM.RequirementID
                        FROM RequirementMaster RM WITH (NOLOCK)
                        WHERE RM.CompanyID = @CompanyID
                                AND RM.IsRemoteLocation = @IsJobRemote;
                    SET @SCNT = @SCNT + 1;
			END;

			---------- Country Wise Requirments filter ---------------------
			--IF @CountryID > 0 
				--BEGIN				
    --                 INSERT INTO #BasicSearchRequirement
    --                        SELECT DISTINCT
    --                               RM.RequirementID
    --                        FROM RequirementMaster RM WITH (NOLOCK)
    --                        WHERE RM.CompanyID = @CompanyID
    --                              AND RM.CountryID = @CountryID;
    --                 SET @SCNT = @SCNT + 1;
				--END

;WITH CTE
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY RequirementID ORDER BY RequirementID) RN,
                             RequirementID
                      FROM #BasicSearchRequirement)
                  INSERT INTO #TempRequirementIDs(RequirementID, Cnt)
                  SELECT CTE.RequirementID, Count(1) Over() Cnt
                         FROM CTE WITH (NOLOCK)
					   INNER JOIN RequirementMASter RM WITH (NOLOCK) ON CTE.RequirementID=rm.RequirementID
					   LEFT JOIN 
						  (
							   SELECT  RequirementID, MAX(PriorityDateFrom)AS PriorityDateFrom,IsPriority FROM RequirementPriorityStartDate WITH	(NOLOCK) WHERE IsPriority=1 
							   GROUP BY RequirementID,IsPriority  
						  )ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID
					   LEFT JOIN RequirementPointsTxn RPT WITH(NOLOCK) ON RPT.RequirementID = RM.RequirementID
					   INNER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID     
					   LEFT JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID 

                         WHERE RN = @SCNT
					   AND RM.IsRAR = @IsRAR 
					   ORDER BY CASE
                          WHEN @OrderBy = 'JobTitleText'
                               AND @SortBy = 'ASC'
                          THEN JT.JobTitleText
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'JobTitleText'
                               AND @SortBy = 'DESC'
                          THEN JT.JobTitleText
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'ClientName'
                               AND @SortBy = 'ASC'
                          THEN CLM.ClientName
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'ClientName'
                               AND @SortBy = 'DESC'
                          THEN CLM.ClientName
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'DueDate'
                               AND @SortBy = 'ASC'
                          THEN CAST(ISNULL(RM.DueDate, RM.RequirementCloseTentativeDate) AS DATE)
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'DueDate'
                               AND @SortBy = 'DESC'
                          THEN CAST(ISNULL(RM.DueDate, RM.RequirementCloseTentativeDate) AS DATE)
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'ClientJobCode'
                               AND @SortBy = 'ASC'
                          THEN RM.ClientJobCode
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'ClientJobCode'
                               AND @SortBy = 'DESC'
                          THEN RM.ClientJobCode
                      END DESC,

                       CASE 
					   WHEN @OrderBy = 'PriorityDateFrom' 
						  AND @SortBy ='ASC'
						THEN  ReqPriorSort.RequirementID 
					END ASC,
					CASE 
					   WHEN @OrderBy = 'PriorityDateFrom'
						  AND @SortBy = 'ASC'
					   THEN RPT.Points 
				    END ASC,
				  CASE 
					   WHEN @OrderBy = 'PriorityDateFrom' 
						  AND @SortBy='DESC' 
						THEN  ReqPriorSort.RequirementID 
					END DESC,
                      CASE
                          WHEN @OrderBy = 'PriorityDateFrom'
                               AND @SortBy = 'DESC'
                          THEN RPT.Points
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 'DESC'
                          THEN RM.CreatedDate
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 'ASC'
                          THEN RM.CreatedDate
                      END ASC
             OFFSET @FirstRec ROWS FETCH NEXT @PageSize ROWS ONLY
            
					OPTION (MAXRECURSION 0)
             ----------- Search Based on All Requirement  

		  ---SElect * from #TempRequirementIDs ---- Testing Purpose...

			SELECT RM.RequirementID,
                    RequirementCode = CASE
                                          WHEN(CLM.ClientName LIKE '%ITCS%'
                                               AND (RM.ClientJobCode IS NOT NULL
                                                    OR RM.ClientJobCode <> ''))
                                          THEN RM.RequirementCode+' - '+RM.ClientJobCode
                                          ELSE RM.RequirementCode
                                      END, -- FOR DOITT - ITCS4 client
                    AM.BaseAddress AS MainAddress,
                    AM.CityName,
                    AM.StateName,
                    AM.ZIPCode,
                    JT.JobTitleText,
                    CLM.ClientName,
                    RD.CreatedDate,
                    RD.ModifiedDate,
                    SearchString = STUFF(
                                        (
                                            SELECT ', '+SearchString
                                            FROM RequirementSearchString RSS WITH (NOLOCK) 
                                            -----START Added by Nehal T - 06/12/2017 ----
                                            WHERE RequirementSearchStringID IN
                                            (
                                                SELECT MIN(RequirementSearchStringID)
                                                FROM RequirementSearchString RSSS WITH (NOLOCK)
                                                WHERE RSSS.RequirementID = RM.RequirementID
                                                GROUP BY SearchString
                                            )
                                            FOR XML PATH('')
                                        ), 1, 1, ''),
                    RUC.RequirementUpdateClientText,
                    RR.BillRateFromClient,
                    RR.PayRateToCandidate,
                    PRT.PayRateTypeText,
                    --RequirementCloseTentativeDate = isnull(FORMAT(RM.DueDate, 'MM/dd/yyyy'), FORMAT(RM.RequirementCloseTentativeDate, 'MM/dd/yyyy')),
				RequirementCloseTentativeDate = CONCAT( CONVERT(varchar(10), ISNULL(DueDate,RequirementCloseTentativeDate  ),101)  ,' ', format(ISNULL(DueDate,RequirementCloseTentativeDate  ),'hh:mm tt')),
                    Owners = STUFF(
                                  (
                                      SELECT ', '+UM.DisplayUserName
                                      FROM RequirementAssignTxn RAS WITH (NOLOCK)
                                           INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RAS.USERID
                                      WHERE ras.IsRequirementAssignedActive = 1
                                            AND RAS.RequirementID = RM.RequirementID
                                      FOR XML PATH('')
                                  ), 1, 1, ''),
                    TotalRejected = vRJT.TotalRejected,
                    TotalSubmission = ISNULL(TSubmission.TotalSubmission, 0),
                    ReadyToSubmit = ISNULL(RTS.ReadyToSubmit, 0),
                    ActiveSubmission = ISNULL(ASb.ActiveSubmission, 0),
                    RequiredSubmission = ISNULL(CASE
                                                    WHEN PositionsOpened = 0
                                                         OR PositionsOpened IS NULL
                                                    THEN CASE
                                                             WHEN Slots = 0
                                                                  OR Slots IS NULL
                                                             THEN 1 - (ISNULL(ASb.ActiveSubmission, 0))
                                                             ELSE Slots - (ISNULL(ASb.ActiveSubmission, 0))
                                                         END
                                                    ELSE CASE
                                                             WHEN Slots = 0
                                                                  OR Slots IS NULL
                                                             THEN PositionsOpened - (ISNULL(ASb.ActiveSubmission, 0))
                                                             ELSE(PositionsOpened * Slots) - (ISNULL(ASb.ActiveSubmission, 0))
                                                         END
                                                END, 0),
                    MailIn =
             (
                 (SELECT COUNT(requirementID)
                 FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                      INNER JOIN EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                 WHERE RequirementID IS NOT NULL
                       AND RequirementID = rm.RequirementID
                       AND EmailFolderID  not in (52, 21) )
				   + 
				   (SELECT COUNT(requirementID)
                 FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)
                      INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID
                 WHERE RequirementID IS NOT NULL
                       AND RequirementID = rm.RequirementID
                       AND EmailFolderID  not in (52, 21))
             ),
                    MailOut =
				 (
					(SELECT COUNT(1)
								FROM EmailToCandidate etc WITH (nolock)
									LEFT JOIN EmailToCandidateTxn ETXN1 WITH (NOLOCK) ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID
									LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID =  RM.RequirementID
									 AND etc.CompanyID = @CompanyID)
					   +
					   (SELECT COUNT(1)
								FROM ArchiveDBData.Sourcepros.EmailToCandidate etc WITH (nolock)
									LEFT JOIN ArchiveDBData.Sourcepros.EmailToCandidateTxn ETXN1 WITH (NOLOCK) ON ETXN1.EmailToCandidateID = etc.EmailToCandidateID
									LEFT JOIN UserMaster UM WITH(NOLOCK) ON UM.UserID = etc.UserID
								WHERE etc.RequirementID =  RM.RequirementID
									 AND etc.CompanyID = @CompanyID)

				 ),
                    ReqPriorSort.IsPriority,
                    Approved = CONVERT(        BIT, (CASE
                                                         WHEN RUT.IsTLApproved = 1
                                                         THEN 1
                                                         ELSE 0
                                                     END)),
                    ST.StatusName,
                    RM.DueDate,
                    IsPipelineReq = CASE
                                        WHEN EXISTS
             (
                 SELECT 1
                 FROM RequirementPipelineTxn WITH (NOLOCK)
                 WHERE PipeLinedRequirementID = rm.RequirementID
             )
                                        THEN 1
                                        ELSE 0
                                    END,
                    CallConfirmedOnPriority =
             (
                 SELECT COUNT(0)
                 FROM Selection S WITH (NOLOCK)
                      LEFT JOIN
                 (
                     SELECT CandidateID,
                            RequirementID,
                            COUNT(0) AS cnt
                     FROM CandidateCallConversationTxn cct WITH (NOLOCK)
                     GROUP BY CandidateID,
                              RequirementID
                 ) CCall ON CCall.CandidateID = s.CandidateID
                            AND CCall.RequirementID = s.RequirementID
                 WHERE s.PriorityID = 1
                       AND s.RequirementID = rm.RequirementID
                       AND CCall.cnt IS NULL
             ),
                    rm.IsVetsRequirement,
                    TeamLeadName = TLUM.DisplayUserName,
                    AccountManagerName = AMUM.DisplayUserName,
                    CallConfirmedOnPriorityCount = SUM(CASE
                                                           WHEN
                                                      (
                                                          SELECT COUNT(0)
                                                          FROM Selection S WITH (NOLOCK)
                                                               LEFT JOIN
                                                          (
                                                              SELECT CandidateID,
                                                                     RequirementID,
                                                                     COUNT(0) AS cnt
                                                              FROM CandidateCallConversationTxn cct WITH (NOLOCK)
                                                              GROUP BY CandidateID,
                                                                       RequirementID
                                                          ) CCall ON CCall.CandidateID = s.CandidateID
                                                                     AND CCall.RequirementID = s.RequirementID
                                                          WHERE s.PriorityID = 1
                                                                AND s.RequirementID = rm.RequirementID
                                                                AND CCall.cnt IS NULL
                                                      ) >= 1
                                                           THEN 1
                                                           ELSE 0
                                                       END) OVER(),
                    Requirement24hrswith0Submissions = SUM(CASE
                                                               WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) >= 24
                                                                    AND ISNULL(TSubmission.TotalSubmission, 0) = 0
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER(),
                    Requirement24hrswithHighPriority = SUM(CASE
                                                               WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) <= 24
                                                               THEN 1
                                                               ELSE 0
                                                           END) OVER(),
                    ApprovedCount = SUM(CASE
                                            WHEN RUT.IsTLApproved = 1
                                                 AND Rut.IsRCApproved = 1
                                            THEN 0
                                            ELSE 1
                                        END) OVER(),
                    IsPriorityCount = SUM(CASE
                                              WHEN ReqPriorSort.IsPriority = 1
                                              THEN 1
                                              ELSE 0
                                          END) OVER(),
                    RPT.Points,
                    ModifiedBy = UM.DisplayUserName,
                    TotalSMS =
             (
                 SELECT COUNT(0)
                 FROM SMSMaster SMS WITH (NOLOCK)
                 WHERE SMS.RequirementID = RM.RequirementID
             ),
                    TotalCall =
             (
                 SELECT COUNT(0)
                 FROM CandidateCallConversationTxn cct WITH (NOLOCK)
                 WHERE cct.RequirementID = RM.RequirementID
             ),
                    TotalCount = Cnt, --COUNT(RM.RequirementID) OVER(),
                    RequirementSkills =	 '',
						 --(
               

							-- SELECT [dbo].[fn_GetSkillsStringByRequirmentID] ( RM.RequirementID )
						 --),
                    PriorityComment = STUFF(
                                           (
                                               SELECT '+, '+RPS.Comments+'--'+CONVERT( NVARCHAR, RPS.PriorityDateFrom, 101)+'--'+ ISNULL(UMM.DisplayUserName,'')
                                               FROM RequirementPriorityStartDate RPS WITH (NOLOCK) 
											   LEFT JOIN UserMaster UMM WITH(NOLOCK) ON RPS.CreatedBy = UMM.UserID
                                               WHERE RPS.RequirementID = RM.RequirementID
                                               ORDER BY RPS.PriorityID DESC
                                               FOR XML PATH('')
                                           ), 1, 2, '')
								   ,J.JobTypeID
								   ,RI.AAI
								   ,RI.TAI
								   ,RM.RequirementDuration
								   ,rm.RequirementOpenDate
								   ,club.ClubName
								   ,PCM.PriorityCategoryName
								   ,CASE WHEN CAST(RM.CREATEDDATE AS DATE) BETWEEN @StartDate AND @EndDate	THEN 'New Reqs'	ELSE 'Old Reqs' END as ReqPriority
								   ,CreatedTime=Convert(varchar,RM.CreatedDate,108) 
								   ,CCM.CategoryName
								   ,RM.ClientID
								   ,ISNULL(Cur.CurrencySymbol,'$') AS CurrencySymbol
             FROM #TempRequirementIDs bsm
                  INNER JOIN RequirementMASter RM WITH (NOLOCK) ON bsm.RequirementID = rm.RequirementID
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN UserMaster TLUM WITH (NOLOCK) ON RUT.TeamLead = TLUM.UserID
                  LEFT OUTER JOIN UserMaster AMUM WITH (NOLOCK) ON RUT.AccountManager = AMUM.UserID
                  LEFT OUTER JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                  LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID
                  LEFT OUTER JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID
                  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID
                  LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementUpdateClient RUC WITH (NOLOCK) ON RUC.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN RequirementRate RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN PayRateTypeMaster PRT WITH (NOLOCK) ON PRT.PayRateTypeID = RR.PayRateTypeID
                  LEFT OUTER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN StatusMaster ST WITH (NOLOCK) ON RST.StatusID = ST.StatusID
                  LEFT OUTER JOIN Beta_vw_TotalSubmission TSubmission WITH (NOLOCK) ON TSubmission.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN Beta_vw_ReadyToSubmit RTS WITH (NOLOCK) ON RTS.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN Beta_vw_ActiveSubmission ASb WITH (NOLOCK) ON ASb.RequirementID = RM.RequirementID
                  LEFT OUTER JOIN Beta_vw_TotalRejected vRJT WITH (NOLOCK) ON vRJT.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementPointsTxn RPT WITH (NOLOCK) ON RPT.RequirementID = RM.RequirementID
                  LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RM.ModifiedBy
				  LEFT JOIN RequirementIndicator RI WITH(NOLOCK) ON RI.RequirementID = RM.RequirementID
                 LEFT OUTER JOIN CategoryMaster CCM WITH(NOLOCK) ON CCM.CategoryID = RM.CategoryID
				  LEFT OUTER JOIN ClubMaster club WITH(NOLOCK) ON club.ClubID= CCM.ClubID
				  LEFT OUTER JOIN PriorityCategoryMaster PCM WITH(NOLOCK) ON PCM.PriorityCategoryID= CLM.PriorityCategoryID
				  LEFT OUTER JOIN
					(
					    SELECT RequirementID,
							 MAX(PriorityDateFrom) AS PriorityDateFrom,
							 IsPriority
					    FROM RequirementPriorityStartDate WITH (NOLOCK)
					    WHERE IsPriority = 1
					    GROUP BY RequirementID,
							   IsPriority
					) ReqPriorSort ON ReqPriorSort.RequirementID = RM.RequirementID
					LEFT OUTER JOIN JobTypeMaster J WITH(NOLOCK) ON RM.JobTypeID=J.JobTypeID
					LEFT OUTER JOIN CurrencyMaster Cur WITH(NOLOCK) ON RM.CountryID = Cur.CountryID
			 WHERE RM.IsRAR = @IsRAR
			   ORDER BY ID
			   OPTION(MAXRECURSION 0, RECOMPILE)
			     ;	

             DROP TABLE #BasicSearchRequirement;
             DROP TABLE #BasicSearchRequirementID;
             DROP TABLE #TempRequirementIDs;

			   --	UPDATE SearchQueryLog WITH(UPDLOCK) 
				--SET ComplationDate = Getdate() 
				--Where SearchQueryLog.SearchQueryLogId in (Select Req_SearchQueryLogId FROM @Req_SearchQueryLogId);
				 
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
			 
			 IF OBJECT_ID('tempdb..#BasicSearchRequirement')IS NOT NULL
			 BEGIN
				DROP TABLE #BasicSearchRequirement;	   
			 END
             IF OBJECT_ID('tempdb..#BasicSearchRequirementID')IS NOT NULL
			 BEGIN
				DROP TABLE #BasicSearchRequirementID;
			 END
             IF OBJECT_ID('tempdb..#TempRequirementIDs')IS NOT NULL
			 BEGIN
				DROP TABLE #TempRequirementIDs;
			 END

		  --	UPDATE SearchQueryLog WITH(UPDLOCK) 
				--SET ComplationDate = Getdate() 
				--Where SearchQueryLog.SearchQueryLogId in (Select Req_SearchQueryLogId FROM @Req_SearchQueryLogId);
         END CATCH;
     END;

GO

