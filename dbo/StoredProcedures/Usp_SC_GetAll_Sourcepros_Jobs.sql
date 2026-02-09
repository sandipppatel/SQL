

CREATE PROCEDURE [Usp_SC_GetAll_Sourcepros_Jobs]
/*    -- =============================================
    -- Author     : Sunil Patel
    -- Create date:	08/02/2022
    -- Description:	To get SOURCEPROS jobs 
    -- Parameters : EXEC Usp_SC_GetAll_Sourcepros_Jobs 'SourcePros',1
    --              
    -- ============================================= */
    -- Add the parameters for the stored procedure here	
--DECLARE
    @Source         VARCHAR(100) = 'SourcePros', 
	@ClientID		INT	= 0	
AS
BEGIN
	BEGIN TRY
    SET NOCOUNT ON;  
     SELECT RM.RequirementID AS JobID,
        CM.ClientName AS Client,
                            JT.JobTitleText AS JobTitle,
                            'SourcePros' AS Source,
                            RM.RequirementJobDescription AS JobDescription,
                            AM.BaseAddress AS Location,
							ZipCode = AM.ZIPCode,                            
                            RI.AAI AS JAIScore,                         
                            RI.TAI AS LAIScore,                          
                            --0 AS RequirementID,
                            0 AS TotalCount, 
							RI.ScoreDate,
							0 AS MatchedCandidateCount,
							RM.CreatedDate						
							

     FROM DBO.[RequirementMaster] RM WITH (NOLOCK)
                          INNER JOIN DBO.JobTitleMaster JT WITH (NOLOCK) ON RM.JobtitleID = JT.JobTitleID
                          INNER JOIN DBO.[ClientMaster] CM WITH (NOLOCK) ON RM.ClientID = CM.ClientID
                          LEFT JOIN  DBO.[RequirementIndicator] RI WITH (NOLOCK) ON RM.RequirementID = RI.RequirementID
                          LEFT JOIN DBO.[RequirementLocation] AS RL WITH (NOLOCK) ON RM.RequirementID = RL.RequirementID
                          LEFT JOIN DBO.[Beta_vw_AddressDetail] AS AM WITH (NOLOCK) ON RL.AddressID = AM.AddressID
                     WHERE EXISTS (Select 1 from DBO.RequirementStatusTxn RST WITH (NOLOCK) where RM.RequirementID = RST.RequirementID  and RST.Statusid  in (1,6,11))
					AND ((@ClientID > 0
                                AND RM.ClientID = @ClientID)
                               OR ((@ClientID IS NULL 
                                    OR @ClientID = 0)
                                   AND RM.ClientID <> 110 ))
END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

