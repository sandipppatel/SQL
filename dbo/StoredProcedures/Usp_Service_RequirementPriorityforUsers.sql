CREATE PROCEDURE [Usp_Service_RequirementPriorityforUsers] 

/*
Author		 :	Sandip Patel
Created ON.	 :	30-05-2017
Description	 :	Get Requirement Priority for Service.
Parameter		 :	exec [Usp_Service_RequirementPriorityforUsers]
*/

AS

     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             
			 DECLARE @param INT= 5;
             DECLARE @cat_point INT= 6;
             DECLARE @bill_point INT= 3, @Min INT= 1;
             IF OBJECT_ID('TEMPDB..#TOPLvl') IS NOT NULL
                 BEGIN
                     DROP TABLE #TOPLvl;
                 END;

             SELECT RUT.AccountManager,
                    RUT.TeamLead,
					RM.RequirementID
             INTO #TOPLvl
             FROM RequirementMaster AS RM WITH (NOLOCK)
                  INNER JOIN RequirementStatusTxn AS RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                  LEFT JOIN RequirementUserTxn AS RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
             WHERE RM.ClientID<>110 
			 AND (
						(
							RM.CreatedDate >= DATEADD(dd, -2, GETDATE())
							AND NOT EXISTS
								  (
									  SELECT 1
									  FROM ClientMaster  WITH (NOLOCK)
									  WHERE ClientName LIKE '%ITCS%'
											AND ClientID = RM.ClientID
								  )
						)
						OR
						(
							GETDATE() between DATEADD(dd, -2, RM.DueDate) AND RM.DueDate
							AND EXISTS
								  (
									  SELECT 1
									  FROM ClientMaster  WITH (NOLOCK)
									  WHERE ClientName LIKE '%ITCS%'
											AND ClientID = RM.ClientID
								  )
						)
					)
                  AND RST.StatusID IN(1, 6)
                  AND NOT EXISTS
				  (
					 SELECT 1
					 FROM [vw_TotalSubmission] v
					 WHERE v.RequirementID = RM.RequirementID
				  )
				  AND TEAMLEAD IS NOT NULL AND ACCOUNTMANAGER IS NOT NULL
 

              IF OBJECT_ID('TEMPDB..#USERS') IS NOT NULL
                 BEGIN
                     DROP TABLE #USERS;
                 END;
		   CREATE TABLE #USERS(TLID int ,AMID int, RN int IDENTITY(1,1))

             
		   INSERT INTO #USERS(TLID,AMID)
             SELECT DISTINCT TeamLead TLID, AccountManager AMID   FROM #TOPLvl



		  --SElect DISTINCT * from #TOPLvl
		  --SElect * from #USERS

             --WITH A
             --     AS (SELECT UserID,
             --                UserEmail,
             --                DisplayUserName
             --         FROM UserMaster
             --         WHERE RoleID = 2
             --               AND IsActive = 1)
             --     SELECT URA.USERID AS TLID,
             --            --UM.DisplayUserName TLNAME,  
             --            A.UserID AS AMID,
             --            --A.DisplayUserName AMNAME, 
             --            --A.UserEmail AMEMAIL
             --            ROW_NUMBER() OVER(ORDER BY URA.USERID,
             --                                       A.UserID) AS RN
             --     INTO #USERS
             --     FROM UserReportAuthority AS URA
             --          JOIN A ON URA.ParentUserID = A.UserID
             --          JOIN UserMaster AS UM ON UM.UserID = URA.UserID
             --     -- WHERE A.UserID = 444
             --     WHERE ura.UserID IN
             --     (
             --         SELECT Teamlead
             --         FROM #TOPLvl
             --     )
             --           AND A.UserID IN
             --     (
             --         SELECT AccountManager
             --         FROM #TOPLvl
             --     );



             WHILE @Min <=
             (
                 SELECT MAX(RN)
                 FROM #USERS
             )
                 BEGIN
                     WITH CTE
                          AS (SELECT RM.RequirementID,
                                     RequirementCode,
                                     CM.CategoryName,
                                     Cat_Point = CASE
                                                     WHEN RM.CategoryID = 1
                                                     THEN @cat_point * @param
                                                     WHEN RM.CategoryID IN(2, 5, 8)
                                                     THEN @cat_point * (@param - 1)
                                                     WHEN RM.CategoryID = 4
                                                     THEN @cat_point * (@param - 2)
                                                     WHEN RM.CategoryID = 3
                                                     THEN @cat_point * (@param - 3)
                                                     WHEN RM.CategoryID IN(6, 7)
                                                     THEN @cat_point * (@param - 4)
                                                     ELSE 0
                                                 END,
                                     Bill_Point = CASE
                                                      WHEN RR.BillRateFromClient > 50
                                                      THEN @bill_point * @param
                                                      WHEN RR.BillRateFromClient BETWEEN 40 AND 50
                                                      THEN @bill_point * (@param - 1)
                                                      WHEN RR.BillRateFromClient BETWEEN 30 AND 40
                                                      THEN @bill_point * (@param - 2)
                                                      WHEN RR.BillRateFromClient BETWEEN 25 AND 30
                                                      THEN @bill_point * (@param - 3)
                                                      WHEN RR.BillRateFromClient BETWEEN 15 AND 25
                                                      THEN @bill_point * (@param - 4)
                                                      ELSE 0
                                                  END,
                     
                                     GrossMargin = CASE
                                                       WHEN RR.BillRateFromClient > 0
                                                       THEN CASE
                                                                WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) > 35
                                                                THEN @bill_point * @param
                                                                WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 30 AND 35
                                                                THEN @bill_point * (@param - 1)
                                                                WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 25 AND 30
                                                                THEN @bill_point * (@param - 2)
                                                                WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) BETWEEN 20 AND 25
                                                                THEN @bill_point * (@param - 3)
                                                                WHEN 100 - ROUND(RR.PayRateToCandidate * 100.0 / RR.BillRateFromClient, 1) < 20
                                                                THEN @bill_point * (@param - 4)
                                                                ELSE 0
                                                            END
                                                       ELSE 0
                                                   END,
                                     LocationPoint =
                              (
                                  SELECT Points
                                  FROM  RequirementPriorityLocationMaster  WITH (NOLOCK)
                                  WHERE LOCATIONNAME LIKE
                                  (
                                      SELECT STM.StateName+'%'
                                      FROM RequirementLocation AS RL  WITH (NOLOCK)
                                           INNER JOIN AddressMaster AS SM WITH (NOLOCK) ON RL.AddressID = SM.AddressID
                                           INNER JOIN ZIPCodeMaster AS ZM WITH (NOLOCK) ON ZM.ZIPCodeID = SM.ZIPCodeID
                                           INNER JOIN CityMaster AS CM WITH (NOLOCK) ON CM.CityID = ZM.CityID
                                           INNER JOIN StateMaster AS STM WITH (NOLOCK) ON STM.StateID = CM.StateID
                                      WHERE RL.RequirementID = RM.RequirementID
                                  )
                              ),
                                     LengthOFProject_Duration = CASE
                                                                    WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), 0))*30 BETWEEN 1 AND 60
                                                                    THEN 3
                                                                    WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), 0))*30 BETWEEN 61 AND 90
                                                                    THEN 4
                                                                    WHEN dbo.RemoveNonNumericCharacters(ISNULL(REPLACE(REPLACE(SUBSTRING(RM.RequirementDuration, PATINDEX('%[0-9]%', RM.RequirementDuration), 2), '-', ''), '+', ''), 0))*30 > 90
                                                                    THEN 5
                                                                    ELSE 0
                                                                END,
                                     CLIENTSTATUS = CASE
                                                        WHEN DATEDIFF(DD, CLM.CreatedDate, GETDATE()) BETWEEN 1 AND 365 / 2
                                                        THEN @cat_point * @param
                                                        WHEN DATEDIFF(DD, CLM.CreatedDate, GETDATE()) BETWEEN 365 / 2 AND 365
                                                        THEN @cat_point * @param
                                                        WHEN DATEDIFF(DD, CLM.CreatedDate, GETDATE()) BETWEEN 365 AND 365 * 2
                                                        THEN @cat_point * (@param - 2)
                                                        WHEN DATEDIFF(DD, CLM.CreatedDate, GETDATE()) > 365 * 2
                                                        THEN @cat_point * (@param - 1)
                                                        ELSE 0
                                                    END,
                                     aum.UserID AS AccountManagerID,
                                     aum.DisplayUserName AS AccountManager,
                                     UTL.UserID AS TeamLeaderID,
                                     UTL.DisplayUserName AS TeamLeader,
                                     SM.StatusName,
                                     ISNULL(AUM.UserEmail, '')+'; '+ISNULL(UTL.UserEmail, '')+'; ' AS EMAILS,
									 --+ISNULL(STUFF(
										--   (
										--       SELECT '; '+UU.UserEmail
										--       FROM UserReportAuthority AS URA WITH (NOLOCK)
										--            LEFT JOIN UserMaster AS UU WITH (NOLOCK) ON UU.UserID = URA.UserID
										--       WHERE URA.ParentUserID = RUT.TeamLead
										--       FOR XML PATH('')
										--   ), 1, 1, ''), '')
						
									ISNULL(CASE WHEN PositionsOpened = 0 OR PositionsOpened IS NULL THEN	
												Slots
											ELSE
												CASE WHEN Slots = 0 OR Slots IS NULL
													THEN PositionsOpened 
												ELSE 
													(PositionsOpened * Slots)
												END
										END,0)as TotalSlots
									,RequirementDetail=RM.RequirementCode +', '+ISNULL(JTM.JobTitleText,'')
										+', '+isnull(City.CityName,'')
										+', '+isnull(STM.StateShortName,'')
									,RM.CreatedDate AS ReqDate
									,Owners = ISNULL(STUFF((SELECT ' / '+  UM.DisplayUserName FROM RequirementAssignTxn RAS WITH (NOLOCK) 
			INNER JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RAS.USERID WHERE ras.IsRequirementAssignedActive=1 AND  RAS.RequirementID = RM.RequirementID FOR XML PATH('')),1,1,''),'Not Assign')
									
                              FROM RequirementMaster AS RM WITH (NOLOCK)
                                   INNER JOIN CategoryMaster AS CM WITH (NOLOCK) ON CM.CategoryID = RM.CategoryID
                                   INNER JOIN RequirementRate AS RR WITH (NOLOCK) ON RR.RequirementID = RM.RequirementID
                                   INNER JOIN RequirementStatusTxn AS RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
                                   INNER JOIN StatusMaster AS SM WITH (NOLOCK) ON RST.StatusID = SM.StatusID
                                   INNER JOIN ClientMaster AS CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID
                                   INNER JOIN RequirementDates AS RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID
                                   LEFT JOIN RequirementUserTxn AS RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
                                   LEFT JOIN USERMASTER AS AUM WITH (NOLOCK) ON AUM.UserID = RUT.AccountManager
                                   LEFT JOIN UserMaster AS UTL WITH (NOLOCK) ON UTL.UserID = RUT.TeamLead
								   INNER JOIN JobTitleMaster AS JTM WITH(NOLOCK) ON jtm.jobtitleId=RM.jobtitleID			
									LEFT JOIN RequirementLocation AS RL WITH(NOLOCK) ON RL.RequirementID=RM.RequirementID
									LEFT JOIN AddressMaster AS AM WITH(NOLOCK)	ON AM.AddressID=RL.AddressID
									LEFT JOIN ZIPCodeMaster AS ZM WITH(NOLOCK)	ON ZM.ZIPCodeID=AM.ZIPCodeID
									LEFT JOIN CityMaster AS City  WITH(NOLOCK)	ON City.CityID=zm.CityID
									LEFT JOIN StateMaster AS STM WITH(NOLOCK) ON STM.StateID=City.StateID
									INNER JOIN #TOPLvl TL on TL.RequirementID = RM.RequirementID
						)

                          SELECT RequirementID,
                                 RequirementCode,
                                 Cat_Point,
                                 Bill_Point,
                                 GrossMargin,
                                 ISNULL(LocationPoint, 0) AS LocationPoint,
                                 ISNULL(LengthOFProject_Duration, 0) AS LengthOFProject_Duration,
                                 ClientStatus,
                                 Total_Point = ISNULL(Cat_Point, 0) + ISNULL(Bill_Point, 0) + ISNULL(GrossMargin, 0) + ISNULL(LocationPoint, 0) + ISNULL(CLIENTSTATUS, 0) + ISNULL(LengthOFProject_Duration, 0),
                                 AccountManagerID,
                                 AccountManager,
                                 TeamLeaderID,
                                 TeamLeader,
                                 StatusName,
                                 EMAILS,
								 TotalSlots,
								 RequirementDetail,
								 ReqPriority = CASE WHEN (ISNULL(Cat_Point, 0) + ISNULL(Bill_Point, 0) + ISNULL(GrossMargin, 0) + ISNULL(LocationPoint, 0) + ISNULL(CLIENTSTATUS, 0) + ISNULL(LengthOFProject_Duration, 0)) BETWEEN 90 AND 100
													THEN 'High'
													WHEN (ISNULL(Cat_Point, 0) + ISNULL(Bill_Point, 0) + ISNULL(GrossMargin, 0) + ISNULL(LocationPoint, 0) + ISNULL(CLIENTSTATUS, 0) + ISNULL(LengthOFProject_Duration, 0)) BETWEEN 80 AND 90
													THEN 'Medium' 
													ELSE 'Low'
												END,												
								 ReqDate,
								 Owners
                          FROM CTE
                          WHERE AccountManagerID IN
                          (
                              SELECT AMID
                              FROM #USERS
                              WHERE RN = @Min
                          )
                                AND TeamLeaderID IN
                          (
                              SELECT TLID
                              FROM #USERS
                              WHERE RN = @Min
                          )
                          ORDER BY Total_Point desc

                     SET @Min = @Min + 1;
                 END;

         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

