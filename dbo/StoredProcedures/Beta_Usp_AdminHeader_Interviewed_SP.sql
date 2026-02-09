

CREATE PROCEDURE [Beta_Usp_AdminHeader_Interviewed_SP]
/*
Author		: Vaibhavi Raval
Created On	: 20 Sept 2021
Description	: AdminHeader shortlisted details traditional staffing...............
 -- ===========================================================================
--Restructure by :  Kunal Adhikari
--Restructure by :  11/Nov/2022
--Purposed : Implemeted generic view [VW_GeneralisedAdminHeader] based on the separated Query and implement them into this  SP. Improving the Performance 
--=========================================================================
--Revised: Brijesh 11/18/2022, CAB 8561 - SLIDE 13 ADDE NEW COLUMN JOBDEPARTMENT
--Revised: Brijesh 11/21/2022, CAB 8619 - MADE CHANGES IN LOCATION FILTER
--Revised: Ravisha 25/07/2023, added parameter @LoginUserID
Parameters	: 
		EXEC  [dbo].[Beta_Usp_AdminHeader_Interviewed_SP_test]
				@PageNo = 1,
				@PageSize = 500,
				@ActionID = 5,
				@StartDate = NULL,
				@EndDate = NULL,
				@LocationID = 1,
				@CompanyID= 1,
				@ClientID = 3
-- Change History
--Sr.No		Updated date		Updated By		Description 
-- 1.		03-Oct-2023			Ravisha			CAB 9917 - Added comma(,) between city and state name for hiring manager location

*/
	-- Add the parameters for the stored procedure here
@PageNo         INT      = 1,
@PageSize       INT      = 50,
@ActionID       INT      = 5,
@StartDate      DATETIME = NULL,
@EndDate        DATETIME = NULL,
@LocationID     VARCHAR(100)      = '1',
@CompanyID      INT      = 0,
@ClientID       INT      = 0,
@RequirementID  INT      = 0,
@UserID INT  = 0,
@DepartmentID  INT			= 0,
@CostCenterNumber VARCHAR(100) = NULL,
@LocationName	  VARCHAR(1000) = NULL,
@RequirementCode		 VARCHAR(100) = NULL,
@LoginUserID  INT = 0
AS
 BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             IF @PageSize IS NULL
                 BEGIN
                     SET @PageSize = 50;
                 END;
             DECLARE @firstRecord INT;
             SET @firstRecord = (@pageNo - 1) * @pageSize;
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

             ----------Select * from HiringStatusMaster
             -----------   Hired Candidate List. Hired Status = 2
		   ;WITH CTE AS(
             SELECT       DISTINCT              VGAH.MultipleSelectionID,
                    CASE
                        WHEN @CompanyID = 1
                             OR (@CompanyID <> 1
                                 --AND CMs.IsVisible = 1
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
                     SubmittedBy = VGAH.DisplayUserName,   
                    VGAH.ActionName AS CurrentAction,
                    SubmissionStatus = IRM.InterviewResultText,
                    ActM.DisplayUserName AS AccountManager,
                    CTM.CityName+', '+STM.StateShortName AS Location,
				--CASE WHEN OAM.ContractTypeID = 1 THEN 'Direct' ELSE 'Contingent'
				'' AS HireType,
				VGAH.ClientJobCode,
				HiringManagers = STUFF
            (
                (
                    SELECT CONCAT('; ', CHMM.ClientHiringManagerName)
                    FROM ClientHiringManagerMaster CHMM WITH (NOLOCK)
                        INNER JOIN RequirementHiringManagerTxn RHMT WITH (NOLOCK) ON RHMT.ClientHiringManagerID = CHMM.ClientHiringManagerID
                    WHERE VGAH.RequirementID = RHMT.RequirementID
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
                                SELECT ISNULL(NULLIF(CONCAT(CHCM.CityName,
								 CASE WHEN CHCM.CityName <> '' AND CHSM.StateShortName <> '' THEN ', ' ELSE '' END
								, NULLIF(CONCAT(CHSM.StateShortName, ''), '')), ' '), '--')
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
                    WHERE VGAH.RequirementID = RHMT.RequirementID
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
                    WHERE VGAH.RequirementID = RHMT.RequirementID
                    FOR XML PATH('')
                )
                , 1, 1, ''
            ),
				    RequirementLocation =  COALESCE(VAD1.CityName+', ', '')+COALESCE(VAD1.StateShortName+' ', '') 
			   --,ISNULL(E.EmploymentStartDate,'') AS ProjectStartDate,
			   ,NULL AS ProjectStartDate,
			   SP.CompanyName as SupportProvider,
			   InterviewDateTime = IM.InterviewDateTime,DM.DepartmentName as JobDepartment
               FROM VW_GeneralisedAdminHeader AS VGAH WITH (NOLOCK)
				   LEFT JOIN MultipleSelection subMS WITH (NOLOCK) ON subMS.SelectionID=VGAH.SelectionID AND subMS.ActionTaken=3
				   INNER JOIN InterviewTxn IT WITh(NOLOCK) ON IT.MultipleSelectionID = VGAH.MultipleSelectionID
				   INNER JOIN InterviewMaster IM WITH(NOLOCk) ON IM.InterviewID = IT.InterviewID
				   INNER JOIN InterviewResultMaster IRM WITH(NOLOCk) ON IRM.InterviewResultID = IM.InterviewResultID
				   LEFT JOIN CompanyMaster SP WITH(NOLOCK) On SP.CompanyID = VGAH.CompanyID
				   LEFT OUTER JOIN UserMaster ActM WITH (NOLOCK) ON ActM.UserID = VGAH.AccountManager
				   INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = VGAH.UserID
				   LEFT JOIN CandidateContactTxn CCTX WITH (NOLOCK) ON CCTX.CandidateID = VGAH.CandidateID				  
                   LEFT JOIN AddressMaster ADM WITH (NOLOCK) ON ADM.AddressID = CCTX.AddressID
                   LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = ADM.ZIPCodeID
                   LEFT JOIN CityMaster CTM WITH (NOLOCK) ON CTM.CityID = ZM.CityID
                   LEFT JOIN StateMaster STM WITH (NOLOCK) ON STM.StateID = CTM.StateID
				   LEFT JOIN @tmpLocation tt ON tt.LocationID = VGAH.CityID
			       LEFT JOIN vw_AddressDetail VAD1 WITH (NOLOCK) ON VAD1.AddressID= VGAH.AddressID 
				   LEFT JOIN DepartmentMaster DM WITH (NOLOCK) ON DM.DepartmentID= VGAH.DepartmentID
             WHERE 
					(@StartDate IS NULL OR @EndDate IS NULL AND 1=1)
                   --AND IM.InterviewResultID IN (3)
			    AND VGAH.ActionID = 5
                   AND VGAH.ActionTaken = 5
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
							 AND VGAH.RequirementID = @RequirementID
                           -- AND EXISTS
                           --(
                           --    SELECT 1
                           --    FROM RequirementAssignTxn RAT WITH (NOLOCK)
                           --    WHERE RAT.RequirementID = @RequirementID
                           --          AND rat.RequirementID = rm.RequirementID
                           --)
						   ))
                   AND VGAH.StatusID <> 10
				   AND ((@DepartmentID IS NOT NULL AND @DepartmentID > 0 AND VGAH.DepartmentID = @DepartmentID)
				  OR ((@DepartmentID IS NULL OR @DepartmentID = 0) AND 1=1))
				  AND ((@CostCenterNumber IS NOT NULL AND @CostCenterNumber <> '' AND VGAH.CostCenterNumber = @CostCenterNumber) OR ((@CostCenterNumber IS NULL OR @CostCenterNumber = '') AND 1=1))
				  AND ((@LocationID IS NOT NULL
								AND VGAH.CityID IN (SELECT CAST(Data AS INT) FROM dbo.Split(@LocationID, ','))) OR (@LocationID IS NULL AND 1 = 1))
				  )
			    SELECT COUNT(0) OVER() AS TotalCount,* FROM CTE
             ORDER BY
             (
                 SELECT NULL
             )
             OFFSET @FIRSTRECORD ROWS
             FETCH NEXT @PAGESIZE ROWS ONLY OPTION (RECOMPILE);

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

