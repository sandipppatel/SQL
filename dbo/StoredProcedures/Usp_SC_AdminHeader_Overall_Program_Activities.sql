
									 
CREATE PROCEDURE [dbo].[Usp_SC_AdminHeader_Overall_Program_Activities] 
--===========================================================
--Author		: Sandip Patel and Sunil Jadhav
--Updated On	: 10 Aug 2022
--Description	: Get detail of Admin Header...
--Parameters	: Exec [Usp_SC_AdminHeader_Overall_Program_Activities] NULL,'2021-01-01','2021-01-31',1,1307,0
--===========================================================
--DECLARE
 /*
 Srno.		UpdatedBy			UpdatedOn			Comment
 1.			Brijesh				09-June-2025		Replaced StatusID <> 7 with 10 (Pipeline)
 */
@LocationID VARCHAR(1000) = NULL,
@StartDate DATETIME= NULL, --'01/01/2021',
@EndDate DATETIME= NULL, --'07/31/2021',
@CompanyID INT= 1,
@ClientID INT= 0,
@RequirementID INT=0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
			 
             DECLARE @tmpLocation TABLE(LocationID INT);
			 
			DECLARE @CostCenterNumber VARCHAR(250)=NULL
			IF(@CostCenterNumber IS NULL OR @CostCenterNumber <> '' )
				BEGIN
					SET @CostCenterNumber =NULL
				END


			 IF(@StartDate IS NULL)
				BEGIN
					SET @StartDate=GETDATE()
				END
			IF(@EndDate IS NULL)
				BEGIN
					SET @EndDate=GETDATE()
				END

			SET @StartDate =DATEADD(D, DATEDIFF(d, 0, @StartDate), 0)					
			SET @EndDate = DATEADD(ms, 86399997, @EndDate);
 
            IF(@LocationID IS NOT NULL OR LEN(@LocationID)>0 )
                BEGIN
                       INSERT INTO @tmpLocation(LocationID)                  
                            SELECT CAST(Data AS INT)                  
                            FROM dbo.Split(@LocationID, ','); 
                END

			CREATE Table #TblRequirement (RequirementID INT primary key)
	 

			

             IF @CompanyID = 0
                OR @CompanyID IS NULL
                 BEGIN
                     SET @CompanyID = 1;
                 END;

				DECLARE @TotalAssignmentCompletedCount INT= 0; 
				DECLARE @OpenJobCount INT = 0;

				DECLARE @newReqTotPos INT= 0, 
						@newReqTotHired INT= 0,
						@newReqTotPositions INT= 0,
						@ClosedJobCount INT=0;

				DECLARE @TotPipelinedJobCount INT = 0,
						@TotActiveJobCount INT= 0;
                DECLARE @activeHeadCount INT= 0;

				DECLARE @TotHired INT = 0, 
				        @TotDirectHired INT, 
						@TotContingentHired INT, 
						@TotConvertToPerm INT= 0,
						@TotConcluded INT = 0,
						@TotNotHired INT = 0,
						@TotalSubmissions INT = 0,
						@TotalInterviews INT = 0,
						@TotalShortlist INT = 0,
						@TotalOffers INT = 0;
				DECLARE @TotalTerminated INT= 0;
				DECLARE @TotalContractorResignation INT= 0, @ClientIDs VARCHAR(1000) = NULL, @DeptID INT = 0;

				IF @ClientID > 0
					BEGIN
						DECLARE @CID INT = -1
						select @CID = ISNULL(ClientID,-1) from ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID=@ClientID 					
						SET @ClientID = @CID						
					END


				--IF @DepartmentName IS NOT NULL AND @DepartmentName <> ''
				--	BEGIN
				--		SET @DeptID = (SELECT DepartmentID FROM DepartmentMaster WITH(NOLOCK) WHERE DepartmentName = @DepartmentName)
				--	END

				--IF @RequirementCode IS NOT NULL AND @RequirementCode <> ''
				--	BEGIN
				--		SELECT @RequirementID = RequirementID FROM RequirementMaster WITH(NOLOCK) WHERE RequirementCode = @RequirementCode
				--	END
				IF @RequirementID IS NULL
					BEGIN
						SET @RequirementID=0
					END
			 -- Beginning of Total Assignment Completed Count (i.e. Employees where EPSM.EPSMID = 3 -- Project completed)
            
			--inisert requirement based on client
			INSERT INTO #TblRequirement(RequirementID)			
			SELECT RequirementID  FROM RequirementMaster RM WITH(NOLOCK)
			WHERE RM.ClientID = @ClientID
				--AND ((@DeptID = 0 AND 1=1) OR (@DeptID > 0 AND RM.DepartmentID = @DeptID))
				--AND ((@CostCenterNumber IS NOT NULL AND RM.CostCenterNumber = @CostCenterNumber) OR (@CostCenterNumber IS NULL  AND 1=1))
				--AND ((@RequirementID = 0 AND 1 = 1) OR (@RequirementID > 0 AND RM.RequirementID = @RequirementID))
				AND RM.CompanyID = @CompanyID
				AND ((@LocationID IS NULL AND 1 = 1) 
						OR (@LocationID IS NOT NULL 
							AND EXISTS (Select 1 from @tmpLocation tt INNER JOIN vw_RequirementLocation AS ReqLocation WITH (NOLOCK) ON tt.LocationID = ReqLocation.StateID
								WHERE ReqLocation.RequirementID = RM.RequirementID)))


	--Select * from @TblRequirement


             SELECT @TotalAssignmentCompletedCount = COUNT(VTAC.CandidateID)
             FROM VW_TotalAssignmentCompleted VTAC WITH (Nolock)
				  INNER JOIN #TblRequirement T ON T.RequirementID=VTAC.RequirementID
             WHERE VTAC.EmploymentProjectStatusMasterID IN (3)
                AND VTAC.StatusID <> 10				
				AND ( CAST(VTAC.OfferAcceptedStartDate AS DATE) <= CAST(@EndDate AS DATE))
					AND (CAST(VTAC.OfferAcceptedEndDate AS DATE) >= CAST(@StartDate AS DATE))

             -- End of Total Assignment Completed Count
			 

			;WITH OpenJobss as ( 
			SELECT   VOJ.RequirementID,
			 OpenJobCount = (case when VOJ.StatusID =1  THEN 1 ELSE 0 END),
			 newReqTotPos = (case when VOJ.StatusID =1  THEN  VOJ.PositionsOpened ELSE 0 END),
			 ClosedJobCount =  (case when VOJ.StatusID =3 AND VOJ.StatusID <> 10  AND NOT EXISTS
						( SELECT 1 FROM RequirementPipelinetxn WITH (NOLOCK)
						  WHERE PipeLinedRequirementID = VOJ.RequirementID) THEN 1 ELSE 0 END),
			 TotPipelinedJobCount = (case when VOJ.StatusID =10  THEN 1 ELSE 0 END),
			 TotActiveJobCount = (case when VOJ.StatusID IN (1, 10)   THEN 1 ELSE 0 END)
			 
             FROM VW_OpenJobs VOJ With (nolock)
				  INNER JOIN #TblRequirement T ON T.RequirementID=VOJ.RequirementID
             WHERE 
				 CAST(VOJ.CreatedDate as DATE) BETWEEN CAST(@StartDate as date) AND  CAST(@EndDate	as DATE)
				)
				Select @OpenJobCount = SUM(OpenJobCount)   ,
					   @newReqTotPos = SUM(newReqTotPos)  ,
					   @ClosedJobCount = SUM(ClosedJobCount)  ,
					   @TotPipelinedJobCount =  SUM(TotPipelinedJobCount)  ,
					   @TotActiveJobCount = SUM(TotActiveJobCount)  
						FROM  OpenJobss



             SELECT @newReqTotHired = COUNT(0)
             FROM VW_Hired AS VNRTH WITH (NOLOCK)
				  INNER JOIN #TblRequirement T ON T.RequirementID=VNRTH.RequirementID
             WHERE               
				  VNRTH.ActionTakenDate >= @StartDate AND  VNRTH.ActionTakenDate <=@EndDate	
					AND   VNRTH.StatusName = 'Open'

             SET @newReqTotPositions = @newReqTotPos - @newReqTotHired;
			 
			 
			 
			 		    
			 --Active Head Count            
             SELECT @activeHeadCount = COUNT(VAHC.SelectionID)
             FROM VW_ActiveHeadCount VAHC WITH (NOLOCK)
				  INNER JOIN #TblRequirement T ON T.RequirementID=VAHC.RequirementID
            WHERE
				 (VAHC.ActionTakenDate <= CAST(@EndDate AS DATE))
									AND (VAHC.EEDate >= CAST(@StartDate AS DATE) )




			  ;WITH Hiredall as (
			  SELECT TotHired = 1,
			   TotContingentHired = CASE WHEN VTH.EmploymentProjectStatusMasterID IN(1) THEN 1 ELSE 0 END,
			   TotDirectHired = CASE WHEN VTH.EmploymentProjectStatusMasterID IN(11) THEN 1 ELSE 0 END, 
			   TotConvertToPerm = CASE WHEN VTH.EmploymentProjectStatusMasterID = 9 THEN 1 ELSE 0 END
				 FROM [VW_Hired] AS VTH
					  INNER JOIN #TblRequirement T ON T.RequirementID=VTH.RequirementID
				 WHERE CAST(VTH.ActionTakenDate as DATE) between CAST(@StartDate as date) AND CAST(@EndDate as DATE)

				)
				Select 	
					@TotHired = SUM(TotHired),
					@TotContingentHired = SUM(TotContingentHired),
					@TotDirectHired = SUM(TotDirectHired),
					@TotConvertToPerm = SUM(TotConvertToPerm)
					FROM   Hiredall
								   
									 


             --Total Rejected Candidate Count
             SELECT @TotNotHired = COUNT(1)
             FROM [VW_NotHired] NH WITH (NOLOCK)
				  INNER JOIN #TblRequirement T ON T.RequirementID=NH.RequirementID
             WHERE 
                    NH.StatusName   <> 'Pipelined'
							 

			 -- Total Terminated
			;WITH Concluded as ( 
			 SELECT TotConcluded = CASE WHEN VTCC.EmploymentProjectStatusMasterID NOT IN(1, 9, 11, 12) THEN 1 else 0 END,
			        TotalTerminated = CASE WHEN VTCC.EmploymentProjectStatusMasterID IN(8) THEN 1 else 0 END,
			        TotalContractorResignation = CASE WHEN VTCC.EmploymentProjectStatusMasterID IN(6) THEN 1 else 0 END
             FROM [VW_Concluded] VTCC WITH (NOLOCK)
				  INNER JOIN #TblRequirement T ON T.RequirementID=VTCC.RequirementID
             WHERE 
                  CAST(VTCC.ActionTakenDate as date) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
				 )
			SELECT 
				@TotConcluded = SUM(TotConcluded),
				@TotalTerminated = SUM(TotalTerminated), 
				@TotalContractorResignation = SUM(TotalContractorResignation)
				FROM  Concluded
                


			 --Total Submission Count						
             SELECT @TotalSubmissions = COUNT(0)
             FROM VW_Submission Sbm WITH (NOLOCK)
				  INNER JOIN #TblRequirement T ON T.RequirementID=Sbm.RequirementID
             WHERE CAST(Sbm.ActionTakenDate as date) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
                AND Sbm.SubmissionStatus = 2
				AND Sbm.StatusID  NOT IN (5,7,8,10, 12,13)


				
								
			 --Total Shortlist Count						
             SELECT @TotalShortlist = COUNT(0)
             FROM VW_Shortlist Shrt WITH (NOLOCK)
				  INNER JOIN #TblRequirement T ON T.RequirementID=Shrt.RequirementID
             WHERE CAST(Shrt.ActionTakenDate as date) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
               	AND Shrt.StatusID  NOT IN (5,7,8,10, 12,13)
				  				
								
								
								  	
			 --Total Interview Count						
             SELECT @TotalInterviews = COUNT(0)
             FROM VW_Interview INTR WITH (NOLOCK)
				  INNER JOIN #TblRequirement T ON T.RequirementID=INTR.RequirementID
             WHERE CAST(INTR.ActionTakenDate as date) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)
               	AND INTR.StatusID  NOT IN (5,7,8,10, 12,13)
               
				
			 --Total Offer Count						
             SELECT @TotalOffers = COUNT(0)
             FROM VW_OfferAccepted OA with (nolock)
				INNER JOIN #TblRequirement T ON T.RequirementID=OA.RequirementID
             WHERE  CAST(OA.ActionTakenDate as date) BETWEEN CAST(@StartDate as DATE) AND CAST(@EndDate as DATE)


			 SELECT     @TotalAssignmentCompletedCount AS TotalAssignmentCompletedCount,
						@OpenJobCount AS TotOpenJobCount,
						@newReqTotPositions AS TotalNewPositions,
						@TotPipelinedJobCount AS TotPipelinedJobCount,
						@TotActiveJobCount AS TotActiveJobCount,
						@activeHeadCount AS ActiveHeadCount,
						@TotHired AS TotHired,
						@TotContingentHired AS TotContingentHired,
						@TotDirectHired AS TotDirectHired,
						@TotConcluded AS TotConcluded,
						@TotConvertToPerm AS TotConvertedToPerm,
						@TotalTerminated AS TotalTerminated,
						@TotalContractorResignation AS TotalContractorResignation,
						@TotNotHired AS TotNotHired,
						@TotalSubmissions AS TotalSubmissions,
						@TotalShortlist AS TotalShortlist,
						@TotalInterviews AS TotalInterviews,
						@TotalOffers AS TotalOffers,
						OverallRetentionRate=CASE WHEN @TotHired>0 THEN
								CONVERT(DECIMAL(9,2), CONVERT(DECIMAL(9,2),(@TotHired-(@TotalContractorResignation+@TotConcluded)))/@TotHired*100)
							ELSE
								0.0
							END,
						@ClosedJobCount AS ClosedJobCount
			
					

					DROP TABLE #TblRequirement
                    
					SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

