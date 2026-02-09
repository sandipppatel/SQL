CREATE VIEW [dbo].[Beta_vw_SickLeaveAct]
AS
     SELECT 14761 AS CityID,
            'East Orange' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '01/06/2015' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 15021 AS CityID,
            'Paterson' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '01/07/2015' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 14859 AS CityID,
            'Irvington' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '01/28/2015' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 15132 AS CityID,
            'Trenton' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '03/04/2015' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 14954 AS CityID,
            'Montclair' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '03/04/2015' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 14864 AS CityID,
            'Jersey City' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '01/24/2014' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 14982 AS CityID,
            'Newark' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '05/29/2014' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 21001 AS CityID,
            'Philadelphia' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '05/13/2015' AS SickleaveStartDate,
            0 AS SLAfterDaysOfEmployement,
            40 AS DaysafterHours
     UNION ALL
     SELECT 15020 AS CityID,
            'Passaic' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '12/31/2014' AS SickleaveStartDate,
            90 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT 19617 AS CityID,
            'Eugene' AS SickCity,
            NULL AS StateID,
            NULL AS SickState,
            '07/01/2015' AS SickleaveStartDate,
            0 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT NULL AS CityID,
            NULL AS SickCity,
            35 AS StateID,
            'NY' AS SickState,
            '04/01/2014' AS SickleaveStartDate,
            120 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT NULL AS CityID,
            NULL AS SickCity,
            7 AS StateID,
            'CA' AS SickState,
            '04/01/2014' AS SickleaveStartDate,
            120 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours
     UNION ALL
     SELECT NULL AS CityID,
            NULL AS SickCity,
            24 AS StateID,
            'MA' AS SickState,
            '04/01/2014' AS SickleaveStartDate,
            120 AS SLAfterDaysOfEmployement,
            30 AS DaysafterHours;

GO

