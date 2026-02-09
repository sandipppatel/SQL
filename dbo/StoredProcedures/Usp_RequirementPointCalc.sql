CREATE PROCEDURE [Usp_RequirementPointCalc] 


 -- =============================================
 --	Author		: Shailesh Desai
 --	Create date	: 08-May-2018
 --	Description	: Insert Requirement Point
 -- Parameters	: Exec [Usp_RequirementPointCalc] 28416
 -- =============================================
  
 @RequirementID INT = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
	BEGIN TRANSACTION;
	   DECLARE @param INT= 5;
	   DECLARE @cat_point INT= 6;
	   DECLARE @bill_point INT= 3;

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
									 
									 ISNULL(CASE WHEN PositionsOpened = 0 OR PositionsOpened IS NULL THEN	
												Slots
											ELSE
												CASE WHEN Slots = 0 OR Slots IS NULL
													THEN PositionsOpened 
												ELSE 
													(PositionsOpened * Slots)
												END
										END,0)as TotalSlots									
									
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
									--INNER JOIN #TOPLvl TL on TL.RequirementID = RM.RequirementID
									Where RM.RequirementID = @RequirementID
						)
				    
					   
					   
                          SELECT RequirementID,
                                 Total_Point = CAST(ISNULL(Cat_Point, 0) + ISNULL(Bill_Point, 0) + ISNULL(GrossMargin, 0) + ISNULL(LocationPoint, 0) + ISNULL(CLIENTSTATUS, 0) + ISNULL(LengthOFProject_Duration, 0)  AS DECIMAL(5,2))                               
                          INTO #TempRequirementPoint FROM CTE                     
                          
					 IF EXISTS(SELECT 1 FROM [RequirementPointsTxn] WITH(NOLOCK) WHERE RequirementID = @RequirementID )
					   BEGIN
						  UPDATE [RequirementPointsTxn] SET Points = T.Total_Point
							 FROM #TempRequirementPoint T WHERE [RequirementPointsTxn].RequirementID = T.RequirementID
					   END 
				    ELSE
					   BEGIN
						  
						  INSERT INTO [RequirementPointsTxn](RequirementID, Points)
						  SELECT RequirementID, Total_Point FROM #TempRequirementPoint
					   END 

		  Commit TRANSACTION;
	END TRY      
     BEGIN CATCH
	   IF @@TRANCOUNT > 0
		  Rollback Transaction
	   EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

