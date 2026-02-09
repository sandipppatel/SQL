
CREATE PROCEDURE [Beta_usp_Requirement_KeywordAndComment]
	/*
	Author		:	Haresh 
	Created date:	31-Aug-2014
	Description	:	Requirement Keyword and Comment Summary...
 	Parameters	:	EXEC [dbo].[Usp_Requirement_KeywordAndComment]
							@PageNo= 2,
							@PageSize  = 50,
							@AccountType = 1
							
	------- Serach by ZipCode ------------ 						
	EXEC [dbo].[Usp_Requirement_KeywordAndComment]
							@PageNo= 1
							,@PageSize  = 50
							,@SearchString = '11101'
							,@AccountType = 1					
							
	------- Serach by Keywords ------------ 						
	EXEC [dbo].[Usp_Requirement_KeywordAndComment]
							@PageNo= 1
							,@PageSize  = 50
							,@SearchString =  '(MSCE or MSCA or CISSP) and (DNS or IIS or TCP) and "windows server" '
							,@AccountType = 1																
							
							
	------- Serach by Comment ------------ 						
	EXEC [dbo].[Usp_Requirement_KeywordAndComment]
							@PageNo= 1
							,@PageSize  = 50
							,@SearchString =  'Ekta:1st Aug 2015: worked on the req.'
							,@AccountType = 1	
							
							EXEC [dbo].[Beta_usp_Requirement_KeywordAndComment]
							@PageNo= 1
							,@PageSize  = 1000
							,@SearchString =  ''
							,@ClientAccountTypeID = 1	
							,@CompanyID = 1
							,	@StartDate	 = 	'2024-02-13'
							,@EndDate ='2024-02-13'
							,@UserID = 0
							,@SourceID = 0						
--Update History :-
----------------------------------------------------------------------------------------------------
--SrNo.                        UpdatedDate                    UpdatedBy                     Description
--1.                           02-Feb-2024					  Kruti Tur                     Added User,source of candidate & requirement keywords date filter in Keywords & Comments tab under Requirement Tab
--2.                           08-Feb-2024					  Kruti Tur                     Resolved paging issue
--3.                           13-Feb-2024					  Kruti Tur                     Added user & date filter
--4.                           14-Feb-2024                    Sunil Jadhav                  Resolved duplication issue 
----------------------------------------------------------------------------------------------------
*/
--DECLARE
    @PageNo INT = 1
	,@PageSize INT = 20
	,@SearchString NVARCHAR(1500) = NULL 
	,@ClientAccountTypeID INT = 1
	,@CompanyID TINYINT = 1
	,@StartDate DATETIME = NULL --  '2023-06-05' 
	,@EndDate DATETIME = NULL -- '2023-12-10' 
	,@UserID INT = 0
	,@SourceID INT = 0
	,@OrderBy                 VARCHAR(50)   = 'CreatedDate'
    ,@SortBy                  VARCHAR(5)    = 'DESC'



AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END

		IF (@UserID IS NULL OR @UserID = '' OR @UserID = 0)
			BEGIN
				SET	@UserID = 0;
			END

		IF @SearchString = ''
			BEGIN
				SET @SearchString =NULL
			END

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @FirstRec INT

		SET @FirstRec = (@PageNo - 1) * @pageSize

		CREATE TABLE #Requirement (RequirementID INT,TotalCount INT)
		
		IF @SearchString IS NOT NULL OR @SearchString <> ''
			BEGIN

			SET  @SearchString =  dbo.udf_ProperStringforFullTextSearch(@SearchString) --------replace(replace(@SearchString,char(147),char(34)),char(148),char(34))

			------------------------------	

				INSERT INTO #Requirement
					Select RequirementID ,count(0) OVER () AS TotalCount
					FROM (
						SELECT distinct RM.RequirementID
								FROM RequirementMaster RM WITH (NOLOCK)
									INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
										ON RST.RequirementID = RM.RequirementID
									LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) 
										ON rm.ClientID = clm.ClientID
								WHERE RST.StatusID = 1 AND
									(	Contains((RM.RequirementJobDescription, RM.RequirementCode)
											,@SearchString))
									AND clm.ClientAccountTypeID = @ClientAccountTypeID
									AND RM.CompanyID=@CompanyID  
									
						Union 
						SELECT distinct RM.RequirementID
								FROM RequirementMaster RM WITH (NOLOCK)
									INNER JOIN RequirementSearchString RSS WITH (NOLOCK) 
										ON RSS.RequirementID = RM.RequirementID
									INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
										ON RST.RequirementID = RM.RequirementID
									LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) 
										ON rm.ClientID = clm.ClientID
								WHERE RST.StatusID = 1 AND
									(Contains(RSS.SearchString,@SearchString))
									AND clm.ClientAccountTypeID = @ClientAccountTypeID
						UNION 					
						SELECT distinct RM.RequirementID
							FROM RequirementMaster RM WITH (NOLOCK)
								INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
									ON RST.RequirementID = RM.RequirementID
								INNER JOIN RequirementLocation RL WITH (NOLOCK) 
									ON RM.RequirementID = RL.RequirementID
								INNER JOIN AddressMASter AM WITH (NOLOCK) 
									ON RL.AddressID = AM.AddressID
								INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) 
									ON AM.ZIPCodeID = ZCM.ZIPCodeID              
								LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) 
									ON rm.ClientID = clm.ClientID
							WHERE RST.StatusID = 1 
								AND CONTAINS(ZipCode, @SearchString)
								AND clm.ClientAccountTypeID = @ClientAccountTypeID
								AND RM.CompanyID=@CompanyID
						UNION 
						SELECT distinct RM.RequirementID
							FROM RequirementMaster RM WITH (NOLOCK)
								INNER JOIN RequirementComment RSS WITH (NOLOCK) 
									ON RSS.RequirementID = RM.RequirementID
								INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
									ON RST.RequirementID = RM.RequirementID
								LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) 
									ON rm.ClientID = clm.ClientID
							WHERE RST.StatusID = 1 
								AND (Contains(RSS.Comment,@SearchString))
								AND clm.ClientAccountTypeID = @ClientAccountTypeID						    			
								AND RM.CompanyID=@CompanyID
								AND CAST( Rss.CreatedDate AS DATE)  BETWEEN  CAST(ISNULL(@StartDate, Rss.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, Rss.CreatedDate) AS DATE)		
										
					)x
			END
		ELSE IF @SearchString IS NULL or @SearchString=''
			BEGIN
				INSERT INTO #Requirement
				SELECT RM.RequirementID,count(0) OVER () AS TotalCount
				FROM RequirementMaster RM WITH (NOLOCK)
					INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
						ON RST.RequirementID = RM.RequirementID
					LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) 
						ON rm.ClientID = clm.ClientID
				WHERE RST.StatusID = 1
					AND clm.ClientAccountTypeID = @ClientAccountTypeID
					AND RM.CompanyID=@CompanyID
			END

			--SELECT * FROM  #REQUIREMENT		------------  Test
			
		---- Print 'Start Search'
		
	;WITH CTE AS(	
	   SELECT  RM.RequirementID
	       ,ROW_NUMBER() OVER (PARTITION BY RM.RequirementID ORDER BY RM.RequirementID ) row_num
			,RM.RequirementCode
			,CASE 
				WHEN PositionsOpened = 0
					OR PositionsOpened IS NULL
					THEN CASE 
							WHEN Slots = 0
								OR Slots IS NULL
								THEN 1
							ELSE Slots
							END
				ELSE CASE 
						WHEN Slots = 0
							OR Slots IS NULL
							THEN PositionsOpened
						ELSE PositionsOpened * Slots
						END
				END AS RequiredSubmission
			,(
				SELECT Count(0)
				FROM Selection S WITH (NOLOCK)
				INNER JOIN SingleSelection SS WITH (NOLOCK) ON SS.SelectionID = S.SelectionID
				WHERE ss.ActionID >= 3
					AND SS.ActionID NOT IN (
						8
						,9
						)
					AND S.RequirementID = RM.RequirementID
				) AS TotalSubmission
			,Owners = ISNULL(STUFF((
						SELECT ',' + UM.DisplayUserName
						FROM UserMaster UM WITH (NOLOCK)
						INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.UserID = UM.UserID
						WHERE RAT.RequirementID = RM.RequirementID
						FOR XML PATH('')
						), 1, 1, ''), '')

			,RAT.UserID
			,Rss.CreatedDate
		FROM #Requirement rt
			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON rt.RequirementID = rm.RequirementID
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) 
				ON RST.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) 
				ON rm.ClientID = clm.ClientID
			INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.RequirementID = rt.RequirementID
			LEFT OUTER JOIN RequirementSearchString Rss WITH (NOLOCK) ON Rss.RequirementID = rt.RequirementID
		WHERE RST.StatusID = 1
			AND clm.ClientAccountTypeID = @ClientAccountTypeID
			--AND ((@UserID = 0 and 1 = 1) OR (@UserID <> 0 and  rt.RequirementID in (select RequirementID from RequirementAssignTxn where UserID = @UserID )))
			AND ((@UserID = 0 and 1 = 1) OR (@UserID <> 0 and  RAT.UserID = @UserID ))
			AND CAST( Rss.CreatedDate AS DATE)  BETWEEN  CAST(ISNULL(@StartDate, Rss.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, Rss.CreatedDate) AS DATE)		
		--ORDER BY RM.RequirementID 


)
SELECT RequirementID,
       RequirementCode,
	   RequiredSubmission,
	   TotalSubmission,
	   Owners,
	   Count(0) OVER () AS TotalCount
FROM CTE
WHERE row_num =1
		 ORDER BY CASE
                          WHEN @OrderBy = 'Users'
                               AND @SortBy = 'ASC'
                          THEN CTE.UserID
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'Users'
                               AND @SortBy = 'DESC'
                          THEN CTE.UserID
                      END DESC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 'ASC'
                          THEN CTE.CreatedDate
                      END ASC,
                      CASE
                          WHEN @OrderBy = 'CreatedDate'
                               AND @SortBy = 'DESC'
                          THEN CTE.CreatedDate
                      END DESC

			OFFSET @FirstRec Rows

				FETCH NEXT @PageSize Rows ONLY
				OPTION (RECOMPILE);
		
		SET NOCOUNT OFF;
		
		drop TABLE #Requirement 
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

