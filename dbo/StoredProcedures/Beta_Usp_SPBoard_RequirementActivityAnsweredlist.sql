CREATE PROCEDURE [dbo].[Beta_Usp_SPBoard_RequirementActivityAnsweredlist]   
 /*  
 Author  : Sandip.  
 Created On : 05/28/2021  
 Description : Get answered Requirement List...  
 Parameters :   
 Exec [dbo].[Beta_Usp_SPBoard_RequirementActivityAnsweredlist]   
   Changed History ------------------------------------------------------------------------  
 SRNo. Date.    Modifier  Description                                                                                                                                                                
 1  07-June-2024    Srishti Gaur      Added a check for statusId CABID:10493   
 2  10-June-2024    Srishti Gaur      Added a check for statusId CABID:10533    
 */  
 @PageNo INT = 1  
 ,@PageSize INT = 20  
 ,@OrderBy VARCHAR(50) = 'RequirementID'  
 ,@SortBy VARCHAR(5) = 'DESC'  
 ,@CompanyID INT  = 0  
 ,@StartDate DATETIME = NULL  
 ,@EndDate DATETIME = NULL  
 ,@RequirementStatusID INT = 0  
 ,@udtAllREQparam [dbo].[AllRequirementIDsType] READONLY  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  
  DECLARE @FirstRec INT;    
        SELECT @FirstRec = (@PageNo - 1) * @PageSize;  
  
  SET @EndDate=DATEADD(ms, 86399997,@EndDate)  
  
  CREATE Table #AllReqIDs(RequirementID INT);  
  INSERT INTO #AllReqIDs SELECT RequirementID FROM @udtAllREQparam OPTION(RECOMPILE);  
  
  CREATE NONCLUSTERED INDEX [IX_#TempAllReqIDs]  
    ON #AllReqIDs ([RequirementID]);  
  
  IF @RequirementStatusID = 0  
  BEGIN  
   SET @RequirementStatusID = NULL  
  END  
  
  DECLARE @IsRequirementStatusID INT = 0  
  IF @RequirementStatusID IS NOT NULL OR @RequirementStatusID <> 0  
  BEGIN  
   SET @IsRequirementStatusID = 1;  
  END  
  --DECLARE @ActualTotalRequirement int  = 0,@AnsweredRequirement int  = 0 , @ResponseRate DECIMAL(5,2) = 0.0  
  --;WITH SubData as(   
  --   SELECT  RM.RequirementID   
  --    , CASE WHEN EXISTS(Select 1 from [VW_Submission] v WITH(NOLOCK) WHERE v.SubmissionStatus = 2 and v.RequirementID = RM.RequirementID
	 -- --AND CAST(v.ActionTakenDate as DATE) BETWEEN  @StartDate AND @EndDate
	 -- )  
  --    THEN 1 ELSE 0 END Answered  
  --   FROM RequirementMaster RM WITH (NOLOCK)  
  --    INNER JOIN #AllReqIDs TCAR ON TCAR.RequirementID = RM.RequirementID  
  --    INNER JOIN RequirementDates RD WITH(NOLOCK) ON RM.RequirementID = RD.RequirementID  
  --    INNER JOIN RequirementstatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID  
  --   WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as DATE) BETWEEN  @StartDate AND @EndDate   
  --     AND RST.Statusid not in (5,7,8,10,12,13,14,15)  -- CABID:10493 and CABID:10533   
  --  )  
  --Select RequirementID INTO #AnsReq from SubData where Answered  = 1  
  
    ---SELECT  @CalculateForOpenPos, @CalculateForActiveOpenPos      
  DECLARE @ActualTotalRequirement int  = 0,@AnsweredRequirement int  = 0 , @ResponseRate DECIMAL(5,2) = 0.0   
  CREATE Table #TotalActualRequirements(RequirementID INT);

  INsert into #TotalActualRequirements(RequirementID)
   SELECT DISTINCT RM.RequirementID       
     FROM RequirementMaster RM WITH (NOLOCK)      
      INNER JOIN #AllReqIDs TCAR ON TCAR.RequirementID = RM.RequirementID      
      INNER JOIN RequirementDates RD ON RM.RequirementID = RD.RequirementID      
      INNER JOIN RequirementstatusTxn RST WITH(NOLOCK) ON RST.RequirementID = RM.RequirementID      
     WHERE  CAST(ISNULL(RD.CreatedDate, RM.CreatedDate) as DATE) BETWEEN  @StartDate AND @EndDate       
       AND RST.Statusid not in (5,7,8,10,12,13,14,15) -- CABID:10493 and CABID:10533  

	   Select  DISTINCT t.RequirementID INTO #AnsReq
		 from [VW_Submission] v WITH(NOLOCK) 
		 INNER JOIN #TotalActualRequirements t ON  v.RequirementID = t.RequirementID 
		 INNER JOIN #AllReqIDs Allreq ON  v.RequirementID = Allreq.RequirementID 
		 WHERE v.SubmissionStatus = 2     
		  and CAST(v.ActionTakenDate as DATE) BETWEEN  @StartDate AND @EndDate    
		   
	 
	 

  
  SELECT   
     RM.RequirementID,  
     RequirementCode = CASE   
       WHEN(CLM.ClientName LIKE '%ITCS%'AND (RM.ClientJobCode IS NOT NULL OR RM.ClientJobCode <> ''))  
       THEN RM.RequirementCode+' - '+RM.ClientJobCode  
        ELSE RM.RequirementCode  
                            END, -- FOR DOITT - ITCS4 client  
                    AM.BaseAddress AS MainAddress,  
                    AM.CityName,  
                    AM.StateName,  
                    AM.ZIPCode,  
                    JT.JobTitleText,  
                    CLM.ClientName,  
                    --RD.CreatedDate,  
                    --RD.ModifiedDate,  
     RM.CreatedDate,  
     RM.ModifiedDate,  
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
     ((  
      SELECT COUNT(requirementID)  
      FROM EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
       INNER JOIN EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
      WHERE RequirementID IS NOT NULL  
       AND RequirementID = rm.RequirementID  
       AND EmailFolderID  not in (52, 21) )  
       + (  
      SELECT COUNT(requirementID)  
      FROM ArchiveDBData.Sourcepros.EmailReceiveFromSvcMaster rvc WITH (NOLOCK)  
         INNER JOIN ArchiveDBData.Sourcepros.EmailReceiveFromSvcRequirement EReq WITH (NOLOCK) ON EReq.EmailReceiveFromSvcID = rvc.EmailReceiveFromSvcID  
       WHERE RequirementID IS NOT NULL  
          AND RequirementID = rm.RequirementID  
          AND EmailFolderID  not in (52, 21))  
      ),  
                    MailOut =  
     ((SELECT COUNT(1)  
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
                                                               --WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) >= 24  
                  WHEN DATEDIFF(hh, RM.CreatedDate, GETDATE()) >= 24  
                                                                    AND ISNULL(TSubmission.TotalSubmission, 0) = 0  
                                                               THEN 1  
                                                               ELSE 0  
                                                           END) OVER(),  
                    Requirement24hrswithHighPriority = SUM(CASE  
                                    --WHEN DATEDIFF(hh, RD.CreatedDate, GETDATE()) <= 24  
                                                               WHEN DATEDIFF(hh, RM.CreatedDate, GETDATE()) <= 24  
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
                    TotalCount = COUNT(RM.RequirementID) OVER(),  
                    RequirementSkills =  
      (  
       SELECT top 1 CONCAT(MandatorySkill1, ', ', MandatorySkill2, ', ', MandatorySkill3, ', ', MandatorySkill4)  
       FROM RequirementSkill  
       WHERE RequirementID = RM.RequirementID  
      ),  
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
           ,CASE WHEN CAST(RM.CREATEDDATE AS DATE) BETWEEN @StartDate AND @EndDate THEN 'New Reqs' ELSE 'Old Reqs' END as ReqPriority  
           ,CreatedTime=Convert(varchar,RM.CreatedDate,108)   
           ,CCM.CategoryName  
  FROM #AnsReq TCAR  
    INNER JOIN RequirementMASter RM WITH (NOLOCK) ON TCAR.RequirementID = rm.RequirementID  
    INNER JOIN RequirementDates RD ON RM.RequirementID = RD.RequirementID  
                  LEFT OUTER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID  
                  LEFT OUTER JOIN RequirementUserTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID  
                  LEFT OUTER JOIN UserMaster TLUM WITH (NOLOCK) ON RUT.TeamLead = TLUM.UserID  
                  LEFT OUTER JOIN UserMaster AMUM WITH (NOLOCK) ON RUT.AccountManager = AMUM.UserID  
                  LEFT OUTER JOIN Beta_vw_AddressDetail AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID  
                  LEFT OUTER JOIN ClientMaster CLM WITH (NOLOCK) ON RM.ClientID = CLM.ClientID  
                  LEFT OUTER JOIN ClientAccountType CATM WITH (NOLOCK) ON CATM.ClientAccountTypeID = CLM.ClientAccountTypeID  
                  LEFT OUTER JOIN JobTitleMASter JT WITH (NOLOCK) ON RM.JobTitleID = JT.JobTitleID  
                  --LEFT OUTER JOIN RequirementDates RD WITH (NOLOCK) ON RD.RequirementID = RM.RequirementID  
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
  
  
 DROP TABLE #AllReqIDs;  
 DROP TABLE #AnsReq;  
  
 SET NOCOUNT OFF  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END;

GO

