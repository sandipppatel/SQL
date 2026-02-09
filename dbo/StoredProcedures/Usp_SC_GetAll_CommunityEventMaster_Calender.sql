
CREATE PROCEDURE [Usp_SC_GetAll_CommunityEventMaster_Calender]
-- =============================================
-- Author		: Haresh Kyada
-- Create Date	: 02 JAN 2023
-- Description	: Get all Event calender based with date range

-- =============================================
@View INT = 0
,@StartDate DATETIME=NULL
,@EndDate DATETIME=NULL
,@CommunityClientID INT=0
,@CommunityGroupID INT =0
,@CommunityMemberID INT =0
,@EventTypeMasterId INT =0
,@PageNo INT = 1
,@PageSize INT = 10
,@OrderBy VARCHAR(50)='CommunityEventID'
,@SortBy VARCHAR(5)='DESC'
,@SearchText AS VARCHAR(500) = NULL
,@Location AS VARCHAR(500) = NULL

AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY	
			
            IF(@View=0)
				BEGIN				
					SELECT CEM.CommunityEventID
						,CEM.EventTitle
						,CEM.EventStartTime as StartDate
						,CEM.EventStartTime
						,CEM.EventEndTime
						,CEM.Location
						,CEM.Description
						,CASE WHEN CEM.CreatedBy=@CommunityMemberID then
							CASE WHEN CEM.IsApproved IS NULL then 'Pending' 
								WHEN  CEM.IsApproved=0 THEN 'Declined'
								ELSE 'Accepted'
								END 
						
						ELSE 
							CASE WHEN CP.EventStatusID=1 Then 'Pending' 
							WHEN CP.EventStatusID=2 Then 'Accepted' 
							WHEN CP.EventStatusID=3 Then 'Declined' 
							WHEN CP.EventStatusID=4 Then 'Undecided' 
							END
						END AS EventStatusText
						,CASE WHEN CEM.CreatedBy=@CommunityMemberID then
							CASE WHEN CEM.IsApproved IS NULL then 0
								WHEN  CEM.IsApproved=0 THEN 1
								ELSE 2
							END
						ELSE 
							CASE WHEN CP.EventStatusID=1 Then 0
							WHEN CP.EventStatusID=2 Then 1
							WHEN CP.EventStatusID=3 Then 2
							WHEN CP.EventStatusID=4 Then 3
							END
						 END AS EventStatus
						,TimeZoneID=ISNULL(TimeZoneID,15) --default EST
						,Duration
					FROM CommunityEventMaster CEM
					LEFT JOIN CommunityEventTypeMaster CM
						ON CM.id=CEM.EventTypeMasterId
					LEFT JOIN CommunityEventParticipant CP WITH(NOLOCK)
						ON CP.CommunityEventID=CEM.CommunityEventID
						 AND CP.CommunityMemberID=@CommunityMemberID 					
		    		WHERE CEM.EventStartTime BETWEEN @StartDate AND @EndDate	
						AND CEM.IsActive=1					 							 			             
						AND CEM.CommunityClientID=@CommunityClientID
						AND ((ISNULL(LEN(@SearchText),0)>0 AND CEM.EventTitle like '%'+@SearchText+'%' OR CEM.Description like '%'+@SearchText+'%' )
						OR (ISNULL(LEN(@SearchText),0)=0 AND 1=1))
						
						AND ((ISNULL(LEN(@Location),0)>0 AND CEM.Location like '%'+@Location+'%' )
						OR (ISNULL(LEN(@Location),0)=0 AND 1=1))
						AND ((@EventTypeMasterId>0 AND  CEM.EventTypeMasterId=@EventTypeMasterId)
							OR(@EventTypeMasterId=0 AND 1=1))	
						AND ((@CommunityGroupID>0 AND  CEM.CommunityGroupID=@CommunityGroupID)
							OR(@CommunityGroupID=0 AND 1=1))	
						AND
						(CEM.CreatedBy=@CommunityMemberID
							OR  CEM.CommunityEventID IN(SELECT CommunityEventID FROM CommunityEventParticipant CEP WITH(NOLOCK) 
								WHERE CEP.CommunityMemberID=@CommunityMemberID)
							)

					END			
				END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

