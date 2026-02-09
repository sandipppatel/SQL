
CREATE PROCEDURE [Usp_GetAll_SMSMaster]

/*
Author		: Shailesh Desai
Created On	: 31/08/2017
Description	: SMS  Usp_GetAll_SMSMaster...............
Parameters	: EXEC  [dbo].[Usp_GetAll_SMSMaster]
				@PageNo  = 1
				,@PageSize  = 20
				,@StartDate  = '11/01/2017'
				,@EndDate  = '02/28/2018'  
*/

@PageNo INT = 1
	,@PageSize INT = 0
	,@ClientID INT = 0
	,@RequirementID INT = 0
	,@CandidateID INT = 0
	,@StartDate DATETIME = NULL --N'2017-05-15'
	,@EndDate DATETIME = NULL  --N'2017-05-31'
	,@ActionID INT = 0
	,@TypeID INT = 0
AS
     BEGIN
         BEGIN TRY
             ---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
             SET NOCOUNT ON;
             DECLARE @firstRecord INT;
             IF(@PageSize = 0)
                 BEGIN
                     SELECT @PageSize = COUNT(0)
                     FROM ClientInteraction;
                 END;
             SET @firstRecord = (@pageNo - 1) * @pageSize;

			 IF @StartDate IS NULL
				BEGIN
					SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()-5000))
				END

			IF @EndDate IS NULL
				BEGIN
					SET @EndDate = GETDATE()
				END;	

             --SELECT SMS.SMSID			
             --	,sms.SMSBody
             --	,FORMAT(sms.SMSDateTime , 'MM/dd/yyyy HH:mm:ss') AS SMSDate
             --	,sms.CandidateID
             --	,ISNULL(NULLIF(CONCAT(cm.FirstName,' ',NULLIF(CONCAT(cm.LastName,' '),' ')),''),cm.Email)AS CandidateName
             --	,SMSStatus = CASE WHEN IsSMSReceiveOrSend = 1 THEN 'Send' ELSE  'Receive' END
             --	,SMSSent = CASE WHEN SMSActualStatus = 1 THEN 'Success' WHEN SMSActualStatus = 0 THEN  'Failed' ELSE '--' END
             --	,Um.DisplayUserName+' X '+isnull(um.Extension,00) AS SMSLogby
             --	,um.UserID as SMSLogByID
             --	,rm.RequirementID
             --	,rm.RequirementCode
             -- 	,COUNT(1) over() as TotalCount			
             --FROM SMSMaster SMS WITH(NOLOCK)			 
             --	INNER JOIN CandidateMaster cm WITH(NOLOCK)
             --		ON cm.CandidateID=SMS.CandidateID			
             --	INNER JOIN UserMaster um WITH(NOLOCK)
             --		ON um.UserID=SMS.UserID
             --	LEFT JOIN RequirementMaster rm with(nolock)
             --		on rm.RequirementID=SMS.RequirementID



             WITH A
                  AS (SELECT DISTINCT
                             IsSMSReceiveOrSend,
                             cm.CandidateID,
                             ISNULL(NULLIF(CONCAT(cm.FirstName, ' ', NULLIF(CONCAT(cm.LastName, ' '), ' ')), ''), cm.Email) AS CandidateName,
							 SMS.SMSDateTime
							 ,SMS.RequirementID
							 ,CMM.ClientID
							 ,SMS.ActionID
							 ,SS.SelectionID						 
                      FROM SMSMaster SMS WITH (NOLOCK)
                           INNER JOIN CandidateMaster cm WITH (NOLOCK) ON cm.CandidateID = SMS.CandidateID
						   INNER Join RequirementMaster RM With(NOLOCK) ON SMS.RequirementID = RM.RequirementID
						   INNER JOIN ClientMaster CMM With(NOLOCK) ON CMM.ClientID = RM.ClientID
						   INNER JOIN Selection SS With(NOLOCK) ON SS.CandidateID = SMS.CandidateID AND SS.RequirementID = SMS.RequirementID),
                  B
                  AS (SELECT ROW_NUMBER() OVER(PARTITION BY CandidateID ORDER BY IsSMSReceiveOrSend) RN,
                             *
                      FROM A),C AS (
                  SELECT  IsSMSReceiveOrSend,
							 CandidateID,
							 CandidateName,
							 ClientID,
							 ActionID,
							 SelectionID,
                         COUNT(1) OVER() AS TotalCount,
                         SMSBody =
                  (
                      SELECT TOP 1 SMSBody
                      FROM SMSMaster SMS WITH (NOLOCK)
                      WHERE sms.CandidateID = B.CandidateID
                      ORDER BY sms.SMSDateTime DESC
                  ),
                         SMSStatus = (
                      SELECT TOP 1 CASE
                                       WHEN IsSMSReceiveOrSend = 1
                                       THEN 'Sent'                                       
                                       ELSE 'Received'
                                   END
                      FROM SMSMaster SMS WITH (NOLOCK)
                      WHERE sms.CandidateID = B.CandidateID
                      ORDER BY sms.SMSDateTime DESC
                  ),
                         SMSSent =
                  (
                      SELECT TOP 1 CASE
                                       WHEN SMSActualStatus = 1
                                       THEN 'Success'
                                       WHEN SMSActualStatus = 0
                                       THEN 'Failed'
                                       ELSE '--'
                                   END
                      FROM SMSMaster SMS WITH (NOLOCK)
                      WHERE sms.CandidateID = B.CandidateID
                      ORDER BY sms.SMSDateTime DESC
                  ),
                         RequirementCode =
                  (
                      SELECT TOP 1 ISNULL(RM.RequirementCode, '-')
                      FROM SMSMaster SMSM WITH (NOLOCK)
                           LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SMSM.RequirementID
                      WHERE SMSM.CandidateID = B.CandidateID
                      ORDER BY SMSM.SMSDateTime DESC
                  ),
				  RequirementID =
                  (
                      SELECT TOP 1 ISNULL(RM.RequirementID, 0)
                      FROM SMSMaster SMSM WITH (NOLOCK)
                           LEFT JOIN RequirementMaster RM WITH (NOLOCK) ON RM.RequirementID = SMSM.RequirementID
                      WHERE SMSM.CandidateID = B.CandidateID
                      ORDER BY SMSM.SMSDateTime DESC
                  ),
                         SMSDate =
                  CAST((
                      SELECT TOP 1 FORMAT(SMS1.SMSDateTime, 'MM/dd/yyyy HH:mm:ss')
                      FROM SMSMaster SMS1 WITH (NOLOCK)
                      WHERE SMS1.CandidateID = B.CandidateID
                      ORDER BY SMS1.SMSDateTime DESC
                  )AS DATETIME)
				  ,TotalSend = (Select Count(0) From SMSMaster SMS2 WITH (NOLOCK)								
								INNER Join RequirementMaster RM2 With(NOLOCK) ON SMS2.RequirementID = RM2.RequirementID								
								Where B.RN = 1 AND SMS2.IsSMSReceiveOrSend = 1 AND (((@ClientId <> 0 AND RM2.ClientID = @ClientId)
																	   OR (@ClientId = 0
																		   AND 1 = 1))
																	  AND ((@RequirementID <> 0
																			AND SMS2.RequirementID = @RequirementID)
																		   OR (@RequirementID = 0
																			   AND 1 = 1))
																	  AND ((@CandidateID <> 0
																			AND SMS2.CandidateID = @CandidateID)
																		   OR (@CandidateID = 0
																			   AND 1 = 1)))
																	AND  CAST( SMS2.SMSDateTime AS DATE) 
																	BETWEEN  CAST(@StartDate AS DATE)
																		AND CAST(@EndDate AS DATE)
																	AND ((@ActionID <> 0
																			AND SMS2.ActionID = @ActionID)
																		   OR (@ActionID = 0
																			   AND 1 = 1))
																	AND ((@TypeID = 1 AND SMS2.IsSMSReceiveOrSend = @TypeID)
																	OR (@TypeID = 2 AND SMS2.IsSMSReceiveOrSend = 0)
																	 OR (@TypeID = 0 AND 1 = 1))
																			   )
				  ,TotalReceive = (Select Count(0) From SMSMaster SMS2 WITH (NOLOCK)
				  INNER Join RequirementMaster RM2 With(NOLOCK) ON SMS2.RequirementID = RM2.RequirementID								
								Where B.RN = 1 AND SMS2.IsSMSReceiveOrSend = 0 AND (((@ClientId <> 0 AND RM2.ClientID = @ClientId)
																	   OR (@ClientId = 0
																		   AND 1 = 1))
																	  AND ((@RequirementID <> 0
																			AND SMS2.RequirementID = @RequirementID)
																		   OR (@RequirementID = 0
																			   AND 1 = 1))
																	  AND ((@CandidateID <> 0
																			AND SMS2.CandidateID = @CandidateID)
																		   OR (@CandidateID = 0
																			   AND 1 = 1)))
																	AND  CAST( SMS2.SMSDateTime AS DATE)
																	BETWEEN  CAST(@StartDate AS DATE)
																		AND CAST(@EndDate AS DATE)
																	AND ((@ActionID <> 0
																			AND SMS2.ActionID = @ActionID)
																		   OR (@ActionID = 0
																			   AND 1 = 1))
																	AND ((@TypeID = 1 AND SMS2.IsSMSReceiveOrSend = @TypeID)
																	OR (@TypeID = 2 AND SMS2.IsSMSReceiveOrSend = 0)
																	 OR (@TypeID = 0 AND 1 = 1))
																			   )
                  FROM B
                  WHERE B.RN = 1				 
					AND
					 (((@ClientId <> 0
                        AND B.ClientID = @ClientId)
                       OR (@ClientId = 0
                           AND 1 = 1))
                      AND ((@RequirementID <> 0
                            AND B.RequirementID = @RequirementID)
                           OR (@RequirementID = 0
                               AND 1 = 1))
                      AND ((@CandidateID <> 0
                            AND B.CandidateID = @CandidateID)
                           OR (@CandidateID = 0
                               AND 1 = 1)))
					AND  CAST( B.SMSDateTime AS DATE) 
								BETWEEN  CAST(@StartDate AS DATE)
									AND CAST(@EndDate AS DATE)
					AND ((@ActionID <> 0
							AND B.ActionID = @ActionID)
							OR (@ActionID = 0 AND 1 = 1))
					AND ((@TypeID = 1 AND B.IsSMSReceiveOrSend = @TypeID)
						OR (@TypeID = 2 AND B.IsSMSReceiveOrSend = 0)
						 OR (@TypeID = 0 AND 1 = 1))
						 )
					SELECT IsSMSReceiveOrSend	,
							 CandidateID,
							 CandidateName	,
							 ClientID	,
							 ActionID	,
							 SelectionID	,
							 TotalCount	,
							 SMSBody	,
							 SMSStatus	,
							 SMSSent	,
							 RequirementCode	,
							 RequirementID	,
							 SMSDate	,
							 TotalSend	,
							 TotalReceive FROM C
                  ORDER BY --B.IsSMSReceiveOrSend, --Remove Order First Show Received
							C.SMSDate DESC	                           
                  OFFSET @firstRecord ROWS FETCH NEXT @pageSize ROWS ONLY;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

