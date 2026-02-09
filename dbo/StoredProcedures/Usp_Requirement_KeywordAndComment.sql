CREATE PROCEDURE [Usp_Requirement_KeywordAndComment]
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
							
*/
	 @PageNo INT = 1
	,@PageSize INT = 20
	,@SearchString NVARCHAR(1500) = NULL 
	,@AccountType INT = 1
AS
BEGIN
	BEGIN TRY
		SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON

		IF @PageSize IS NULL
			SET @PageSize = 10

		DECLARE @FirstRec INT

		SET @FirstRec = (@pageNo - 1) * @pageSize
		Set  @SearchString =  dbo.udf_ProperStringforFullTextSearch(@SearchString) --------replace(replace(@SearchString,char(147),char(34)),char(148),char(34))
			CREATE TABLE #Requirement (
				RequirementID INT
				,TotalCount INT
				)

			IF @SearchString IS NOT NULL
				OR @SearchString <> ''
			BEGIN
			------------------------------	
			INSERT INTO #Requirement
			Select RequirementID ,count(0) OVER () AS TotalCount
			from (
			SELECT distinct RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
						LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
						WHERE RST.StatusID = 1 AND
							(	Contains((RM.RequirementJobDescription, RM.RequirementCode)
									,@SearchString))
							AND clm.ClientAccountTypeID = @AccountType			
			Union 
			SELECT distinct RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN RequirementSearchString RSS WITH (NOLOCK) ON RSS.RequirementID = RM.RequirementID
						INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
						LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
						WHERE RST.StatusID = 1 AND
							(Contains(RSS.SearchString,@SearchString))
							AND clm.ClientAccountTypeID = @AccountType
			UNION 					
			SELECT distinct RM.RequirementID
					FROM RequirementMaster RM WITH (NOLOCK)
						  INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
						  INNER JOIN RequirementLocation RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
						  INNER JOIN AddressMASter AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
						  INNER JOIN ZIPCodeMASter ZCM WITH (NOLOCK) ON AM.ZIPCodeID = ZCM.ZIPCodeID              
							LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
						  Where RST.StatusID = 1 AND
						   CONTAINS(ZipCode, @SearchString)
						   AND clm.ClientAccountTypeID = @AccountType
			UNION 
			SELECT distinct RM.RequirementID
						FROM RequirementMaster RM WITH (NOLOCK)
						INNER JOIN RequirementComment RSS WITH (NOLOCK) ON RSS.RequirementID = RM.RequirementID
						INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
						LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
						WHERE RST.StatusID = 1 AND
							(Contains(RSS.Comment,@SearchString))
							AND clm.ClientAccountTypeID = @AccountType						    			
										
			)x
		
				
	
				
		END
		ELSE IF @SearchString IS NULL or @SearchString=''
		BEGIN
			INSERT INTO #Requirement
			SELECT RM.RequirementID
				,count(0) OVER () AS TotalCount
			FROM RequirementMaster RM WITH (NOLOCK)
			INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
			LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
			WHERE RST.StatusID = 1
				AND clm.ClientAccountTypeID = @AccountType
			
		END

		---	SELECT * FROM  #REQUIREMENT		------------  Test
			
		---- Print 'Start Search'
		
		SELECT RM.RequirementID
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
			,TRName = ISNULL(STUFF((
						SELECT ',' + UM.DisplayUserName
						FROM UserMaster UM WITH (NOLOCK)
						INNER JOIN RequirementAssignTxn RAT WITH (NOLOCK) ON RAT.UserID = UM.UserID
						WHERE RAT.RequirementID = RM.RequirementID
						FOR XML PATH('')
						), 1, 1, ''), '')
			,Count(1) OVER () AS TotalCount
		FROM #Requirement rt
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rt.RequirementID = rm.RequirementID
		INNER JOIN RequirementStatusTxn RST WITH (NOLOCK) ON RST.RequirementID = RM.RequirementID
		LEFT OUTER JOIN ClientMaster clm WITH (NOLOCK) ON rm.ClientID = clm.ClientID
		WHERE RST.StatusID = 1
			AND clm.ClientAccountTypeID = @AccountType
		ORDER BY RM.RequirementID 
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

