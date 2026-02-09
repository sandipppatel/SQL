
CREATE PROCEDURE [Beta_Usp_AdminHeader_TotalActiveHeadCount_SP]
-- =============================================
-- Author:		Vaibhavi Raval
-- Create date: 17 Aug 2021
-- Description:	AdminHeader Total active head count details traditional staffing...............
-- ===========================================================================
--Restructure by :  Kunal Adhikari
--Restructure by :  11/Nov/2022
--Purposed : Implemeted generic view [VW_GeneralisedAdminHeader] based on the separated Query and implement them into this  SP. Improving the Performance 
--=========================================================================
--Revised: Brijesh 26/09/2022, CAB 8418 - Replaced State with City in location filters
--Revised: Brijesh 11/18/2022, CAB 8561 - SLIDE 13 ADDE NEW COLUMN JOBDEPARTMENT
--Revised: Brijesh 11/21/2022, CAB 8619 - MADE CHANGES IN LOCATION FILTER
--Revised: Ravisha 25/07/2023, added parameter @LoginUserID
		/*EXEC  [dbo].[Beta_Usp_AdminHeader_TotalActiveHeadCount_SP_temp]
		 	@PageNo = 1,
				@PageSize = 500,
				@ActionID = 7,
				@StartDate = NULL,
				@EndDate = NULL,
				@LocationID = '1',
				@HiringStatusID = 2,
				@CompanyID	=1,		
				@ClientID		=1095,
				@RequirementID	= 0,
				@UserID			= 0,	
				@DepartmentID	= 0,	
				@CostCenterNumber = NULL,	
				@LocationName	= NULL,
				@RequirementCode = 'JPMC-0001'
				*/	
-- =============================================
	-- Add the parameters for the stored procedure here
@PageNo				INT      = 1,
@PageSize			INT      = 20,
@ActionID			INT      = 0,
@StartDate			DATETIME = NULL,
@EndDate			DATETIME = NULL,
@LocationID			VARCHAR(500)  = '1',
@CompanyID			INT      = 0,
@ClientID			INT      = 0,
@RequirementID		INT      = 0,
@UserID				INT      = 0,
@IsHeadCount		INT		= 1,
@HiringStatusID		INT		= 2,
@Flag				INT = 0,
@DepartmentID		INT			  = 0,
@CostCenterNumber	VARCHAR(100)  = NULL,
@LocationName		VARCHAR(1000) = NULL,
@RequirementCode	VARCHAR(100) = NULL,
@LoginUserID  INT = 0
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	BEGIN TRY
			IF @PageSize IS NULL
                 BEGIN
                     SET @PageSize = 20;
                 END;
             DECLARE @firstRecord INT;
             SET @firstRecord = (@PageNo - 1) * @PageSize;
             IF @LocationID = 'null'
                OR @LocationID = '0'
                OR @LocationID = ''
                OR @LocationID = '1'
                 BEGIN
                     SET @LocationID = NULL;
                 END;

		 DECLARE @Inhouse INT =0,@InHouseClientID INT = 110
			 DECLARE @ClientIDs VARCHAR(1000) = NULL, @CID INT = 0
			 IF @ClientID = 110
			 BEGIN
				SET @Inhouse = 1
			 END
			 IF @ClientID > 0
				BEGIN					
					select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID
				END
				ELSE 
				BEGIN
					SELECT @ClientIDs = STUFF((SELECT ',' + CAST(CMSP.ClientID as VARCHAR)
							   FROM clientAtsTxn CMSP WITH(NOLOCK)
							   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CMSP.ClientID = CM.ClientID
							   GROUP BY CMSP.ClientID
							   FOR XML PATH(''), TYPE).value('text()[1]','NVARCHAR(max)'), 1, LEN(','), '')
				END

		 DECLARE @tmpLocation TABLE(LocationID INT);
             IF(@LocationName IS NOT NULL AND @LocationName <> '')
                 BEGIN
                     INSERT INTO @tmpLocation(LocationID)
                            SELECT DISTINCT CM.CityID
                            FROM CityMaster CM WITH(NOLOCK) 
							INNER JOIN STATEMASTER SM WITH (NOLOCK) ON SM.StateID = CM.StateID
							 INNER JOIN CountryMaster COM WITH (NOLOCK) ON SM.StateID = COM.CountryID
							WHERE CONCAT(LTRIM(RTRIM(CM.CityName)),', ',LTRIM(RTRIM(SM.StateShortName)),' ', LTRIM(RTRIM(COM.CountryShortName)))
							 IN (select replace(Data,'!~!',',') from dbo.split(@LocationName, ',') )
END;
             --ELSE
             --    BEGIN
             --        INSERT INTO @tmpLocation(LocationID)
             --               SELECT DISTINCT CityID
             --               FROM CityMaster WITH (NOLOCK);
             --    END;

				 IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''
				BEGIN
					SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode
				END
		 
				 ;WITH CTE AS(
					SELECT DISTINCT						   
					VGAH.MultipleSelectionID,
					CASE
                    WHEN @CompanyID = 1 OR (@CompanyID <> 1 --AND CMs.IsVisible = 1
					)
                    THEN VGAH.ClientName
                    ELSE '--'
                    END ClientName,
                    ISNULL(VGAH.ClientContactName, '--') AS VendorManager,
                    ISNULL(VGAH.ContactNumber, '') AS ContactNumber,
                    VGAH.RequirementCode,
                    VGAH.RequirementID,
                    VGAH.JobTitleText,
                    VGAH.CandidateID,
                    ISNULL(NULLIF(CONCAT(FirstName, ' ', NULLIF(CONCAT(LastName, ' '), ' ')), ''), VGAH.Email) AS CandidateName,
                    VGAH.Email,
                    VGAH.Home,
                    VGAH.Mobile,
                    VGAH.Fax,
                    VGAH.Work,
                    VGAH.WorkExt,
                    VGAH.ActionTakenDate				,
                    --,UM.DisplayUserName as SubmittedBy -commented by nehal	
                     SubmittedBy = SubUM.DisplayUserName,   
                    VGAH.ActionName AS CurrentAction,
                    SubmissionStatus = EPSM.EmploymentProjectStatusText,
                    ActM.DisplayUserName AS AccountManager,
                    CTM.CityName+', '+STM.StateShortName AS Location,
					CASE WHEN OAM.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent' END HireType,
					VGAH.ClientJobCode,
					HiringManagers = STUFF(
                                          (
                                              SELECT CASE
                                                         WHEN EXISTS
                                              (
                                                  SELECT 1
                                                  FROM DepartmentMaster DM WITH (NOLOCK)
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID
                                              )
                                                         THEN ', '+CHMM.ClientHiringManagerName+' | '+
                                              (
                                                  SELECT DM.DepartmentName
                                                  FROM DepartmentMaster DM WITH (NOLOCK)
                                                  WHERE DM.DepartmentID = CHMM.DepartmentID
                                              )
                                                         ELSE ', '+CHMM.ClientHiringManagerName
                                                     END
                                              FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
                                                   INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
                                              WHERE VGAH.RequirementID = RHMT.RequirementID
                                              FOR XML PATH('')
                                          ), 1, 1, ''),
				    RequirementLocation =  COALESCE(VAD1.CityName+', ', '')+COALESCE(VAD1.StateShortName+' ', '') 
					,ISNULL(E.EmploymentStartDate,'') AS ProjectStartDate,
					SP.CompanyName as SupportProvider,DM.DepartmentName as JobDepartment
				FROM VW_GeneralisedAdminHeader AS VGAH WITH (NOLOCK)
			      INNER JOIN OfferAcceptedTxn AS OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = VGAH.MultipleSelectionID
                  INNER JOIN OfferAcceptedMaster AS OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                  INNER JOIN HiringStatusMaster AS HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
				  INNER JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = VGAH.CompanyID
				  LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = VGAH.AccountManager
				  INNER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK) ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                  LEFT OUTER JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                  LEFT OUTER JOIN Employment E WITH (NOLOCK) ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
                  LEFT OUTER JOIN EmploymentProjectStatusMaster EPSM WITH (NOLOCK) ON EPSD.EmploymentProjectStatusMasterID = EPSM.EmploymentProjectStatusMasterID
                  LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = VGAH.CandidateID
                  LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = CCTX.AddressID
                  LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID
                  LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID
                  LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID
				  LEFT JOIN @tmpLocation tt ON tt.LocationID = VGAH.CityID	
				  LEFT JOIN vw_AddressDetail VAD1 WITH (NOLOCK) ON VAD1.AddressID= VGAH.AddressID
				  LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID
				  LEFT OUTER JOIN
				  (
					SELECT EmploymentOATXNID,
                        EmploymentExpectedEndDate AS EEDate,
                        ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
						FROM EmploymentEnd
				  ) enddate ON enddate.EmploymentOATXNID = EOATXN.EmploymentOATXNID
                    AND enddate.destrank = 1   
					LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3
				  LEFT JOIN UserMaster SubUM WITH (NOLOCK) ON SubUM.UserID = subMS.UserID   
             WHERE 
					VGAH.ActionID = 7
                    AND VGAH.ActionTaken = 7
                    AND OAM.HiringStatusID = 2
                    --AND ((@Flag = 0 AND EPSD.EmploymentProjectStatusMasterID IN (1,12)) OR (@Flag =1 AND EPSD.EmploymentProjectStatusMasterID IN (1)))	
					AND EPSD.EmploymentProjectStatusMasterID IN (1) --,12 -- removed as there is no such status exists in SP
                    AND ((@CompanyID = 1
                       AND 1 = 1)
                      OR (@CompanyID > 1
                          AND VGAH.CompanyID = @CompanyID))
                 AND (((@CID IS NULL
                         OR @CID = 0) AND VGAH.ClientID <> 110
                        AND (@ClientIDs IS NOT NULL AND @ClientIDs <> '' AND VGAH.ClientID IN
							(
								SELECT Data
								FROM dbo.Split(@ClientIDs, ',')
							)))
                       OR ((@CID IS NOT NULL
                            AND @CID > 0 AND @CID <> @InHouseClientID)
                           AND VGAH.ClientID = @CID))
                AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(VGAH.ClientID<>@InHouseClientID)))
                 AND (((@RequirementID IS NULL
                        OR @RequirementID = 0)
                       AND 1 = 1)
                      OR ((@RequirementID IS NOT NULL
                           AND @RequirementID > 0)
                          AND VGAH.RequirementID = @RequirementID))
						--AND RST.StatusID <> 10
						--AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(ISNULL(@StartDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE) AND CAST(ISNULL(@EndDate, ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate)) AS DATE))     
						AND ((@Flag = 0 AND (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE)) <= CAST(@EndDate AS DATE)
						AND (CAST(ISNULL(enddate.EEDate, ISNULL(E.ModifiedDate, oam.OfferAcceptedEndDate)) AS DATE)) >= CAST(@StartDate AS DATE))
						OR (@Flag  = 1 AND 1=1))
				   AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)
				  OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))
				  AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))
				  AND ((@LocationID IS NOT NULL
								AND VGAH.CityID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))
				   )
			    
				SELECT COUNT(0) OVER() AS TotalCount,* FROM CTE
             ORDER BY ActionTakenDate DESC;
			 --OFFSET @firstRecord rows
			 --FETCH NEXT @PageSize ROWS ONLY OPTION (RECOMPILE);

            SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH

	SET NOCOUNT OFF;
END

GO

