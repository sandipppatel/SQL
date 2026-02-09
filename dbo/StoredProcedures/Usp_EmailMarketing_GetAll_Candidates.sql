CREATE PROCEDURE [Usp_EmailMarketing_GetAll_Candidates]
-- =============================================
-- Author : Drashti Patel
-- Create date : 17th July 2020
-- Description : Select Candidates from CandidateMaster to Import in Email Marketing tool
-- =============================================
-- Add the parameters for the stored procedure here	
--DECLARE
@PageNo INT= 1, 
@PageSize INT= 20000, 
@ClientID VARCHAR(4000)= '', -- INT      = 0,
@ActionID VARCHAR(200)= '7', --INT      = 0,
@HiringStatusID VARCHAR(200)= '2,3', --INT      = 0,
@EmploymentStatusID VARCHAR(500)= '1', --INT      = 0,
@CategoryID VARCHAR(500)= '', 
@StartDate DATETIME= null ,--'2020-01-01', 
@EndDate DATETIME= null, --'2020-12-31', --'2020-01-31',
@IncludPaging BIT= 1
AS
BEGIN
    BEGIN TRY
        -- SET NOCOUNT ON added to prevent extra result sets from

        SET NOCOUNT ON;
        IF(@ClientID IS NULL)
            BEGIN
                SET @ClientID = '';
            END;
        IF(@ActionID IS NULL)
            BEGIN
                SET @ActionID = '';
            END;
        IF(@HiringStatusID IS NULL)
            BEGIN
                SET @HiringStatusID = '';
            END;
        IF(@EmploymentStatusID IS NULL)
            BEGIN
                SET @EmploymentStatusID = '';
            END;
        IF(@CategoryID IS NULL)
            BEGIN
                SET @CategoryID = '';
            END;
        DECLARE @FirstRec INT;
        SELECT @FirstRec = (@PageNo - 1) * @PageSize;
        IF(@IncludPaging = 0)
            BEGIN
                SET @pageSize = 1000;--(SELECT COUNT(1) FROM ContactMaster);
            END;
        IF OBJECT_ID('tempdb..#UserByLocation') IS NOT NULL
            BEGIN
                DROP TABLE #UserByLocation;
            END;
	  IF OBJECT_ID('tempdb..#ClientAccountRequirment') IS NOT NULL
            BEGIN
                DROP TABLE #ClientAccountRequirment;
            END;
        IF @ActionID = '3'
            BEGIN
                DECLARE @ClientAccountTypeID INT= 0, @LocationID INT= 1;
                CREATE TABLE #UserByLocation(UserID INT);
		
                --get  user by location
                IF @LocationID = 1
                    BEGIN
                        INSERT INTO #UserByLocation
                               SELECT UserID
                               FROM UserMaster WITH (NOLOCK);
                    END;
                ELSE
                    BEGIN
                        INSERT INTO #UserByLocation
                               SELECT UserID
                               FROM UserMaster WITH (NOLOCK)
                               WHERE LocationID = @LocationID;
                    END;

                -- get requirement ats by client account
                CREATE TABLE #ClientAccountRequirment(RequirementID INT);
                IF @ClientAccountTypeID = 0
                    BEGIN
                        SET @ClientAccountTypeID = NULL;
                    END;
                INSERT INTO #ClientAccountRequirment
                       SELECT rm.RequirementID
                       FROM RequirementMaster RM WITH (NOLOCK)
                            INNER JOIN ClientMaster CLIENT WITH (NOLOCK) ON RM.ClientID = CLIENT.ClientID
                       WHERE CLIENT.ClientAccountTypeID = ISNULL(@ClientAccountTypeID, CLIENT.ClientAccountTypeID);

                 SELECT CM.CandidateID,
                            CM.FirstName,
                            CM.LastName,
                            CM.Email,
                            CM.Mobile,
                            COUNT(0) OVER() AS TotalCount,
					   ms.SelectionID, ms.MultipleSelectionID
					FROM MultipleSelection MS WITH (NOLOCK) 
			INNER JOIN SingleSelection SS WITH (NOLOCK) 					on ss.SelectionID=MS.SelectionID
			INNER JOIN Selection S WITH (NOLOCK) 					on S.SelectionID=Ms.SelectionID
			INNER JOIN dbo.SubmissionTXN AS ST WITH (NOLOCK)					ON ST.MultipleSelectionID = MS.MultipleSelectionID
			INNER JOIN dbo.SubmissionMaster AS SM WITH (NOLOCK) 					ON SM.SubmissionID = ST.SubmissionID
			LEFT JOIN dbo.SubmissionByUser AS SU WITH (NOLOCK) ON SU.submissionId = SM.SubmissionID
			INNER JOIN CandidateMaster CM WITH (NOLOCK) 					on S.CandidateID=CM.CandidateID
			INNER JOIN RequirementMaster RM  WITH (NOLOCK) 					on S.RequirementID=RM.RequirementID	
			INNER JOIN JobTitleMaster JTM  WITH (NOLOCK) 					on JTM.JobTitleID=RM.JobTitleID
			INNER JOIN ClientMaster CMs WITH (NOLOCK) 					on cms.ClientID=RM.ClientID
			LEFT JOIN RequirementVMSManager RVM WITH (NOLOCK) 					on Rvm.RequirementID=RM.RequirementID
			LEFT JOIN ClientContactTxn CCT WITH (NOLOCK) 					on cct.ClientContactTxnID=rvm.ClientContactTxnID
			INNER JOIN ActionMaster AM WITH (NOLOCK) 					on SS.ActionID=AM.ActionID
			LEFT JOIN RequirementUserTxn RUT WITH (NOLOCK) 					on RUT.RequirementID=RM.RequirementID
			LEFT JOIN UserMaster RC WITH (NOLOCK) 					on RC.UserID=RUt.ResourceCoordinator
			INNER JOIN UserMaster UM WITH (NOLOCK)					on um.UserID=Ms.UserID
			LEFT JOIN  CandidateContactTxn CCTX WITH (NOLOCK)		on CCTX.CandidateID=CM.CandidateID
			LEFT JOIN AddressMaster ADM WITH (NOLOCK)		on ADM.AddressID = CCTX.AddressID
			LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK)		on ZM.ZIPCodeID= ADM.ZIPCodeID
			LEFT JOIN CityMaster CTM WITH (NOLOCK)		on CTM.CityID= ZM.CityID
			LEFT JOIN StateMaster STM WITH (NOLOCK)		on STM.StateID=CTM.StateID
			INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=S.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID	    
                     WHERE  MS.ActionTaken = 3 
					 AND SM.SubmissionStatus = 2
					 AND SS.ActionID >= 3					 
				     AND ((@ClientID = '' and 1=1)
                               OR (@ClientID != '' AND RM.ClientID in (Select Data from dbo.Split(@ClientID,','))))


       			     AND ((@CategoryID = ''
                                AND 1 = 1)
                               OR (@CategoryID != ''
                                   AND RM.CategoryID in (Select Data from dbo.Split(@CategoryID,',') )))


                         AND ((@StartDate IS NULL
                                      AND 1 = 1)
                                     OR (@StartDate IS NOT NULL
                                         AND CAST( MS.ActionTakenDate AS DATE) 
								    BETWEEN  CAST(ISNULL(@StartDate, MS.ActionTakenDate) AS DATE)
									    AND CAST(ISNULL(@EndDate, MS.ActionTakenDate) AS DATE)		
								 ))
					   
                ORDER BY CM.FirstName
                OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                OPTION (MAXRECURSION 0)
			  ;
            END;
        ELSE
        IF @ActionID = '7'
            BEGIN
		  IF OBJECT_ID('tempdb..#HiredList') IS NOT NULL
		  BEGIN
				DROP TABLE #HiredList;
		  END
		  IF OBJECT_ID('tempdb..#NotHiredList') IS NOT NULL
		  BEGIN
				DROP TABLE #NotHiredList;
		  END

		  CREATE TABLE #NotHiredList (CandidateID INT NULL,
                       FirstName varchar(150) null,
                       LastName varchar(150) null,
                       Email varchar(150) null,
                       Mobile varchar(150) null,
                       SelectionID INT  NULL,
                       MultipleSelectionID	INT NULL)
			 CREATE TABLE #HiredList (CandidateID INT NULL,
                       FirstName varchar(150) null,
                       LastName varchar(150) null,
                       Email varchar(150) null,
                       Mobile varchar(150) null,
                       SelectionID INT  NULL,
                       MultipleSelectionID	INT NULL)
				   	

		  IF CHARINDEX('3',@HiringStatusID )>=1 
		  BEGIN
			 INSERT INTO #NotHiredList(CandidateID,FirstName,LastName,Email,Mobile,SelectionID,MultipleSelectionID)

			 SELECT CC.CandidateID,
                 CC.FirstName,
                       CC.LastName,
                       CC.Email,
                       CC.Mobile,
                       ms.SelectionID,
                       ms.MultipleSelectionID	
				    	
			from  OfferAcceptedMaster OAM WITH(NOLOCK)	
				INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK)
					ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.MultipleSelectionID=OAT.MultipleSelectionID
				INNER JOIN Selection S WITH(NOLOCK)
					ON S.SelectionID=MS.SelectionID
				INNER JOIN RequirementMaster RM WITH(NOLOCK)
					ON RM.RequirementID=S.RequirementID
				INNER JOIN JobTitleMaster JTM WITH(NOLOCK)
					ON JTM.JobTitleID=RM.JobTitleID
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=RM.ClientID
				INNER JOIN CategoryMaster CatM WITH (NOLOCK)
					ON CatM.CategoryID = RM.CategoryID
				INNER JOIN RequirementUserTxn RUT WITH(NOLOCK)
					ON RUT.RequirementID=RM.RequirementID
				LEFT OUTER JOIN UserMaster RCName WITH(NOLOCK)
					ON RCName.UserID=RUT.ResourceCoordinator
				LEFT OUTER JOIN UserMaster ACname WITH(NOLOCK)
					ON ACname.UserID=RUT.AccountManager
				INNER JOIN CandidateMaster CC WITH(NOLOCK)
					ON CC.CandidateID=S.CandidateID
				INNER JOIN SingleSelection SS WITH(NOLOCK)
					ON SS.SelectionID=S.SelectionID
				INNER JOIN ActionMaster AM WITH(NOLOCK)
					ON AM.ActionID=SS.ActionID
				INNER JOIN HiringStatusMaster HSM WITH(NOLOCK)
					ON HSM.HiringStatusID=OAM.HiringStatusID
				LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOATXN WITH (NOLOCK)
					ON EOATXN.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
				LEFT OUTER JOIN CandidatePortal CP WITH(NOLOCK)
					ON CP.CandidateID=CC.CandidateID
				LEFT OUTER JOIN PortalNameMaster PNM WITH(NOLOCK)
					ON PNM.PortalNameID=CP.PortalNameID
				LEFT JOIN Employment E WITH (NOLOCK) 
					ON EOATXN.EmploymentOATXNID = E.EmploymentOATXNID
				
			
				WHERE  ss.CompanyID=1 
					AND ( CAST( ISNULL(oam.ModifiedDate,oam.CreatedDate)  AS DATE) 
					BETWEEN  CAST(ISNULL(@StartDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE)
						AND CAST(ISNULL(@EndDate, ISNULL(oam.ModifiedDate,oam.CreatedDate)  ) AS DATE))	
					AND OAM.HiringStatusID = 3
					AND SS.ActionID =  7 								
					AND Ms.ActionTaken = 7
					AND ((@ClientID = '' AND 1 = 1) OR (@ClientID != '' AND RM.ClientID in ( SELECT data FROM DBO.Split(@ClientID, ','))))
					AND ((@CategoryID = ''
						    AND 1 = 1)
						   OR (@CategoryID != ''
							  AND RM.CategoryID IN
							 (
								SELECT Data
								FROM dbo.Split(@CategoryID, ',')
							 )))
					 AND CM.ClientAccountTypeID = 1
                OPTION (MAXRECURSION 0)


		  END

		  IF @HiringStatusID <> '3'
		  BEGIN
			 INSERT INTO #HiredList(CandidateID,FirstName,LastName,Email,Mobile,SelectionID,MultipleSelectionID)

                SELECT CM.CandidateID,
                       CM.FirstName,
                       CM.LastName,
                       CM.Email,
                       CM.Mobile,
                       ms.SelectionID,
                       ms.MultipleSelectionID
                --- MS.CreationDate, E.EmploymentStartDate,EE.EEDate
                FROM Selection S WITH (NOLOCK)
                     INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
                     INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = S.CandidateID
                     INNER JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = S.RequirementID
                     INNER JOIN ClientMaster CL WITH (NOLOCK) ON RM.ClientID = CL.ClientID
                     INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
                     LEFT JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
                     LEFT JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
                     LEFT JOIN HiringStatusMaster HSM WITH (NOLOCK) ON HSM.HiringStatusID = OAM.HiringStatusID
                     LEFT JOIN EmploymentOfferAcceptedTXN EOAT WITH (NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
                     LEFT JOIN EmploymentProjectStatusDetail EPSD WITH (NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
                     LEFT JOIN Employment E WITH (NOLOCK) ON E.EmploymentOATXNID = EOAT.EmploymentOATXNID
                     LEFT OUTER JOIN
                (
                    SELECT EmploymentOATXNID,
                           EmploymentExpectedEndDate AS EEDate,
                           ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate DESC) destrank
                    FROM EmploymentEnd WITH (NOLOCK)
                ) EE ON EE.EmploymentOATXNID = EOAT.EmploymentOATXNID
                        AND EE.destrank = 1
                WHERE CM.Email IS NOT NULL
                      AND MS.ActionTaken = SS.ActionID
                      AND SS.ActionID = 7
                      AND Cl.ClientAccountTypeID = 1
                      AND S.CompanyID = 1
                      AND ((((@HiringStatusID != ''
                              AND (EXISTS
                                  (
                                      SELECT 1
                                      FROM dbo.split(@HiringStatusID, ',')
                                      WHERE Data = 2
                                  ))
                            AND OAM.HiringStatusID = 2)
                           AND ((@EmploymentStatusID = ''
                                 AND 1 = 1
                                 AND EPSD.EmploymentProjectStatusMasterID IN(1, 10, 11))
                      OR (@EmploymentStatusID != ''
                          AND EPSD.EmploymentProjectStatusMasterID IN
                         (
                             SELECT data
                             FROM dbo.Split(@EmploymentStatusID, ',')
                         ))))
                OR (@HiringStatusID != ''
                    AND (EXISTS
                        (
                            SELECT 1
                            FROM dbo.split(@HiringStatusID, ',')
                            WHERE Data = 1
                        ))
                AND OAM.HiringStatusID = 1)
            --    OR (@HiringStatusID != ''
            --        AND (EXISTS
            --            (
            --                SELECT 1
            --                FROM dbo.split(@HiringStatusID, ',')
            --                WHERE Data = 3
            --            ))
            --AND OAM.HiringStatusID = 3)
		  )
        OR (@HiringStatusID = ''
            AND 1 = 1))

        AND ((@ClientID = ''
              AND 1 = 1
              AND ((EXISTS
                   (
                       SELECT 1
                       FROM dbo.split(@HiringStatusID, ',')
                       WHERE Data = 2
                   )
              AND OAM.HiringStatusID = 2
              AND RM.ClientID <> 110)
             OR (EXISTS
                (
                    SELECT 1
                    FROM dbo.split(@HiringStatusID, ',')
                    WHERE Data IN(1)
                )
                AND OAM.HiringStatusID IN(1)
                AND 1 = 1)))
                    OR (@ClientID != ''
                        AND RM.ClientID IN
                       (
                           SELECT Data
                           FROM dbo.Split(@ClientID, ',')
                       )))
                AND ((@CategoryID = ''
                      AND 1 = 1)
                     OR (@CategoryID != ''
                         AND RM.CategoryID IN
                        (
                            SELECT Data
                            FROM dbo.Split(@CategoryID, ',')
                        )))
                        AND ((@StartDate IS NULL
                              AND 1 = 1)
                             OR (@StartDate IS NOT NULL
                                 AND ((CAST(OAM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                                       AND (EXISTS
                                           (
                                               SELECT 1
                                               FROM dbo.split(@HiringStatusID, ',')
                                               WHERE Data = 1
                                           ))
                                 AND OAM.HiringStatusID = 1)
                        --     OR (CAST(ISNULL(oam.ModifiedDate, oam.CreatedDate) AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                        --         AND (EXISTS
                        --             (
                        --                 SELECT 1
                        --                 FROM dbo.split(@HiringStatusID, ',')
                        --                 WHERE Data = 3
                        --             ))
                        --AND OAM.HiringStatusID = 3)
                    OR (CAST(ISNULL(E.EmploymentStartDate, oam.OfferAcceptedStartDate) AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
                        AND (EXISTS
                            (
                                SELECT 1
                                FROM dbo.split(@HiringStatusID, ',')
                                WHERE Data = 2
                            ))
                    AND OAM.HiringStatusID = 2))))

                OPTION (MAXRECURSION 0)
						 
								    
								

                ----AND CM.CandidateID = 1242738
					   
               
		  END

			 Select *,
                       COUNT(0) OVER() AS TotalCount
			  from (
    			 Select CandidateID,
                            FirstName,
                            LastName,
                            Email,
                            Mobile FROM  #NotHiredList
			 UNION ALL
			 Select CandidateID,
                            FirstName,
                            LastName,
                            Email,
                            Mobile FROM  #HiredList
			 )X 
			  ORDER BY FirstName--CandidateID
                OFFSET @FirstRec ROWS FETCH NEXT @pageSize ROWS ONLY
                OPTION(RECOMPILE);

			 DROP TABLE #NotHiredList
			 DROP TABLE #HiredList
            END;
    END TRY
    BEGIN CATCH
        EXEC dbo.uspErrorHandling;
    END CATCH;
END;

GO

